require("dotenv").config();
const path = require("node:path");
const crypto = require("node:crypto");
const express = require("express");
const cors = require("cors");

let oracledb;
let MongoClient;
try { oracledb = require("oracledb"); } catch (_) { oracledb = null; }
try { ({ MongoClient } = require("mongodb")); } catch (_) { MongoClient = null; }

const app = express();
const PORT = Number(process.env.PORT || 3000);
const sessions = new Map();
let oraclePool;
let mongoClient;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, "..", "frontend")));

async function oracle() {
  if (!oracledb) throw new Error("Oracle driver is not installed. Run npm install in backend.");
  oracledb.outFormat = oracledb.OUT_FORMAT_OBJECT;
  if (!oraclePool) oraclePool = await oracledb.createPool({
    user: process.env.ORACLE_USER, password: process.env.ORACLE_PASSWORD,
    connectString: process.env.ORACLE_CONNECT_STRING, poolMin: 1, poolMax: 5
  });
  return oraclePool.getConnection();
}

async function mongo() {
  if (!MongoClient) throw new Error("MongoDB driver is not installed. Run npm install in backend.");
  if (!mongoClient) { mongoClient = new MongoClient(process.env.MONGODB_URI || "mongodb://127.0.0.1:27017"); await mongoClient.connect(); }
  return mongoClient.db(process.env.MONGODB_DATABASE || "bookstore");
}

function hash(password) { return crypto.scryptSync(password, "bookline-salt", 64).toString("hex"); }
function issueSession(user) { const token = crypto.randomBytes(32).toString("hex"); sessions.set(token, user); return token; }
function currentUser(req) { const header = req.headers.authorization || ""; return sessions.get(header.startsWith("Bearer ") ? header.slice(7) : ""); }
function requireAuth(req, res, next) { const user = currentUser(req); if (!user) return res.status(401).json({ error: "Authentication required" }); req.user = user; next(); }
function requireAdmin(req, res, next) { requireAuth(req, res, () => req.user.role === "admin" ? next() : res.status(403).json({ error: "Admin access required" })); }
function sendError(res, error) { console.error(error); res.status(500).json({ error: error.message || "Server error" }); }

app.get("/api/health", async (_req, res) => res.json({ ok: true, oracleDriver: Boolean(oracledb), mongoDriver: Boolean(MongoClient) }));

app.get("/api/books", async (req, res) => {
  try {
    if (process.env.CATALOG_SOURCE === "mongodb") {
      const db = await mongo(); return res.json(await db.collection("books").find({}, { projection: { _id: 0 } }).toArray());
    }
    const connection = await oracle();
    try {
      const result = await connection.execute(`SELECT b.isbn, b.title, b.edition, b.price, b.publication_date, b.stock_quantity, p.publisher_name AS publisher,
        (SELECT LISTAGG(a.first_name || ' ' || a.last_name, ', ') WITHIN GROUP (ORDER BY ba.author_order) FROM book_author ba JOIN author a ON a.author_id = ba.author_author_id WHERE ba.book_isbn = b.isbn) AS authors,
        (SELECT LISTAGG(c.category_name, ', ') WITHIN GROUP (ORDER BY c.category_name) FROM book_category bc JOIN category c ON c.category_id = bc.category_category_id WHERE bc.book_isbn = b.isbn) AS categories,
        CASE WHEN e.isbn IS NOT NULL THEN 'EBOOK' WHEN pb.isbn IS NOT NULL THEN 'PRINTED' ELSE NULL END AS format_type
        FROM book b JOIN publisher p ON p.publisher_id = b.publisher_publisher_id LEFT JOIN ebook e ON e.isbn = b.isbn LEFT JOIN printedbook pb ON pb.isbn = b.isbn ORDER BY b.title`);
      res.json(result.rows);
    } finally { await connection.close(); }
  } catch (error) { sendError(res, error); }
});

app.post("/api/auth/register", async (req, res) => {
  const { firstName, lastName, email, password } = req.body;
  if (!firstName || !lastName || !email || !password || password.length < 6) return res.status(400).json({ error: "First name, last name, email and a 6-character password are required" });
  let connection;
  try {
    connection = await oracle();
    const exists = await connection.execute("SELECT customer_id FROM customer WHERE email = :email", { email });
    if (exists.rows.length) return res.status(409).json({ error: "An account with that email already exists" });
    const idResult = await connection.execute("SELECT NVL(MAX(customer_id), 0) + 1 AS NEXT_ID FROM customer");
    const customerId = idResult.rows[0].NEXT_ID;
    await connection.execute("INSERT INTO customer (customer_id, first_name, last_name, email) VALUES (:id, :firstName, :lastName, :email)", { id: customerId, firstName, lastName, email });
    await connection.execute("INSERT INTO customer_auth (customer_id, password_hash) VALUES (:id, :passwordHash)", { id: customerId, passwordHash: hash(password) });
    await connection.commit(); res.status(201).json({ customerId, firstName, lastName, email });
  } catch (error) { if (connection) await connection.rollback(); sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.post("/api/auth/login", async (req, res) => {
  const { email, password } = req.body;
  if (email === process.env.ADMIN_EMAIL && password === process.env.ADMIN_PASSWORD) return res.json({ token: issueSession({ role: "admin", email }), role: "admin", email });
  let connection;
  try {
    connection = await oracle();
    const result = await connection.execute("SELECT c.customer_id, c.first_name, c.last_name, c.email, ca.password_hash FROM customer c JOIN customer_auth ca ON ca.customer_id = c.customer_id WHERE c.email = :email", { email });
    const user = result.rows[0];
    if (!user || user.PASSWORD_HASH !== hash(password)) return res.status(401).json({ error: "Invalid email or password" });
    res.json({ token: issueSession({ role: "customer", customerId: user.CUSTOMER_ID, firstName: user.FIRST_NAME, lastName: user.LAST_NAME, email: user.EMAIL }), role: "customer", firstName: user.FIRST_NAME, lastName: user.LAST_NAME, email: user.EMAIL });
  } catch (error) { sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.put("/api/account", requireAuth, async (req, res) => {
  if (req.user.role !== "customer") return res.status(403).json({ error: "Customer account required" });
  const { firstName, lastName, email } = req.body;
  let connection;
  try {
    connection = await oracle();
    await connection.execute("UPDATE customer SET first_name = :firstName, last_name = :lastName, email = :email WHERE customer_id = :customerId", { firstName, lastName, email, customerId: req.user.customerId });
    await connection.commit(); res.json({ firstName, lastName, email });
  } catch (error) { if (connection) await connection.rollback(); sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.post("/api/books", requireAdmin, async (req, res) => {
  const { isbn, title, edition = "1st", price, publicationDate, stockQuantity, publisherId, publisherName, authorId, authorName, categoryId, categoryName } = req.body;
  let connection;
  try {
    connection = await oracle();
    let resolvedPublisherId = publisherId;
    let resolvedCategoryId = categoryId;
    if (!resolvedPublisherId && publisherName) { const result = await connection.execute("SELECT publisher_id FROM publisher WHERE publisher_name = :publisherName", { publisherName }); if (result.rows.length) resolvedPublisherId = result.rows[0].PUBLISHER_ID; }
    if (!resolvedCategoryId && categoryName) { const result = await connection.execute("SELECT category_id FROM category WHERE category_name = :categoryName", { categoryName }); if (result.rows.length) resolvedCategoryId = result.rows[0].CATEGORY_ID; }
    let resolvedAuthorId = authorId;
    if (!resolvedAuthorId && authorName) { const result = await connection.execute("SELECT author_id FROM author WHERE first_name || ' ' || last_name = :authorName", { authorName }); if (result.rows.length) resolvedAuthorId = result.rows[0].AUTHOR_ID; }
    if (!resolvedPublisherId || !resolvedCategoryId || !resolvedAuthorId) return res.status(400).json({ error: "A valid author, publisher and category are required" });
    await connection.execute("INSERT INTO book (isbn, title, edition, price, publication_date, stock_quantity, publisher_publisher_id) VALUES (:isbn, :title, :edition, :price, NVL(:publicationDate, SYSDATE), :stockQuantity, :publisherId)", { isbn, title, edition, price, publicationDate: publicationDate || null, stockQuantity: stockQuantity === "" ? null : stockQuantity, publisherId: resolvedPublisherId });
    await connection.execute("INSERT INTO book_author (book_isbn, author_author_id, author_order) VALUES (:isbn, :authorId, 1)", { isbn, authorId: resolvedAuthorId });
    if (resolvedCategoryId) await connection.execute("INSERT INTO book_category (book_isbn, category_category_id) VALUES (:isbn, :categoryId)", { isbn, categoryId: resolvedCategoryId });
    await connection.commit(); res.status(201).json({ isbn, title });
  } catch (error) { if (connection) await connection.rollback(); sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.put("/api/books/:isbn", requireAdmin, async (req, res) => {
  let connection;
  try {
    connection = await oracle();
    let publisherId = req.body.publisherId;
    if (!publisherId && req.body.publisherName) { const result = await connection.execute("SELECT publisher_id FROM publisher WHERE publisher_name = :publisherName", { publisherName: req.body.publisherName }); if (result.rows.length) publisherId = result.rows[0].PUBLISHER_ID; }
    await connection.execute("UPDATE book SET title = NVL(:title, title), price = NVL(:price, price), stock_quantity = :stockQuantity, publisher_publisher_id = NVL(:publisherId, publisher_publisher_id) WHERE isbn = :isbn", { isbn: req.params.isbn, title: req.body.title || null, price: req.body.price || null, stockQuantity: req.body.stockQuantity === "" ? null : req.body.stockQuantity, publisherId: publisherId || null });
    if (req.body.authorId || req.body.authorName) {
      let authorId = req.body.authorId;
      if (!authorId) { const result = await connection.execute("SELECT author_id FROM author WHERE first_name || ' ' || last_name = :authorName", { authorName: req.body.authorName }); if (result.rows.length) authorId = result.rows[0].AUTHOR_ID; }
      if (!authorId) return res.status(400).json({ error: "A valid author is required" });
      await connection.execute("DELETE FROM book_author WHERE book_isbn = :isbn", { isbn: req.params.isbn });
      await connection.execute("INSERT INTO book_author (book_isbn, author_author_id, author_order) VALUES (:isbn, :authorId, 1)", { isbn: req.params.isbn, authorId });
    }
    if (req.body.categoryId || req.body.categoryName) {
      let categoryId = req.body.categoryId;
      if (!categoryId) { const result = await connection.execute("SELECT category_id FROM category WHERE category_name = :categoryName", { categoryName: req.body.categoryName }); if (result.rows.length) categoryId = result.rows[0].CATEGORY_ID; }
      if (!categoryId) return res.status(400).json({ error: "A valid category is required" });
      await connection.execute("DELETE FROM book_category WHERE book_isbn = :isbn", { isbn: req.params.isbn });
      await connection.execute("INSERT INTO book_category (book_isbn, category_category_id) VALUES (:isbn, :categoryId)", { isbn: req.params.isbn, categoryId });
    }
    await connection.commit(); res.json({ updated: true, isbn: req.params.isbn });
  } catch (error) { if (connection) await connection.rollback(); sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.delete("/api/books/:isbn", requireAdmin, async (req, res) => {
  let connection;
  try {
    connection = await oracle();
    const used = await connection.execute("SELECT COUNT(*) AS ITEM_COUNT FROM order_item WHERE book_isbn = :isbn", { isbn: req.params.isbn });
    if (used.rows[0].ITEM_COUNT > 0) return res.status(409).json({ error: "This book is used by an existing order and cannot be deleted" });
    await connection.execute("DELETE FROM book WHERE isbn = :isbn", { isbn: req.params.isbn });
    await connection.commit(); res.json({ deleted: true, isbn: req.params.isbn });
  } catch (error) { if (connection) await connection.rollback(); sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.get("/api/orders/:id", async (req, res) => {
  let connection;
  try { connection = await oracle(); const result = await connection.execute(`SELECT o.order_id, o.status, o.total_amount, p.payment_status, d.delivery_status, d.courier_name, d.tracking_number FROM orders o LEFT JOIN payment p ON p.orders_order_id = o.order_id LEFT JOIN delivery d ON d.orders_order_id = o.order_id WHERE o.order_id = :id`, { id: Number(req.params.id) }); if (!result.rows.length) return res.status(404).json({ error: "Order not found" }); res.json(result.rows[0]); } catch (error) { sendError(res, error); } finally { if (connection) await connection.close(); }
});

app.get("*", (_req, res) => res.sendFile(path.join(__dirname, "..", "frontend", "index.html")));
const server = app.listen(PORT, () => console.log(`Bookline API running at http://localhost:${PORT}`));
process.on("SIGINT", async () => { if (oraclePool) await oraclePool.close(0); if (mongoClient) await mongoClient.close(); server.close(() => process.exit(0)); });
