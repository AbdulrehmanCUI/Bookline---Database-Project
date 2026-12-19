// Online Bookstore - MongoDB queries (run in mongosh: use bookstore, then paste one block at a time)
use("bookstore");

// ---------- 1. insertOne ----------
db.customers.insertOne({
  customer_id: 9, first_name: "Maryam", last_name: "Saeed",
  email: "maryam.saeed@example.com", phone: "0308-1000009",
  registration_date: new Date("2026-12-18")
});

// ---------- 2. insertMany ----------
db.books.insertMany([
  { isbn: "9789690000308", title: "MongoDB Basics", edition: "1st", price: 1900,
    publication_date: new Date("2026-12-01"), stock_quantity: 20,
    publisher: "Margalla Press", authors: [{ name: "Omar Raza", country: "Pakistan" }],
    categories: ["Computer Science"], format: { type: "PRINTED", weight_grams: 500, page_count: 300 } },
  { isbn: "9789690000315", title: "Learning NoSQL", edition: "1st", price: 1400,
    publication_date: new Date("2026-12-05"), stock_quantity: 35,
    publisher: "Indus Publishing House", authors: [{ name: "Sara Ahmed", country: "Pakistan" }],
    categories: ["Computer Science"], format: { type: "PRINTED", weight_grams: 450, page_count: 260 } }
]);

// ---------- 3. findOne ----------
db.books.findOne({ isbn: "9789690000011" });

// ---------- 4. find (filter + projection) ----------
db.books.find({ price: { $gt: 2000 } }, { _id: 0, title: 1, price: 1 });
db.books.find({ categories: "Computer Science" }, { _id: 0, title: 1, price: 1 });
db.books.find({ "format.type": "EBOOK" }, { _id: 0, title: 1, "format.file_format": 1 });

// ---------- 5. sort + limit ----------
db.books.find({}, { _id: 0, title: 1, price: 1 }).sort({ price: -1 }).limit(3);   // 3 most expensive

// ---------- 6. countDocuments ----------
db.books.countDocuments({});
db.books.countDocuments({ publisher: "Margalla Press" });
db.orders.countDocuments({ status: "DELIVERED" });

// ---------- 7. updateOne ----------
db.books.updateOne({ isbn: "9789690000028" }, { $set: { price: 1600 } });

// ---------- 8. updateMany ----------
db.books.updateMany({ categories: "Computer Science" }, { $mul: { price: 0.9 } });   // 10% discount
db.orders.updateMany({ status: "CONFIRMED" }, { $set: { status: "SHIPPED" } });

// ---------- 9. deleteOne ----------
db.customers.deleteOne({ customer_id: 9 });

// ---------- 10. deleteMany ----------
db.books.deleteMany({ isbn: { $in: ["9789690000308", "9789690000315"] } });

// ---------- 11. aggregate ----------
// (a) Total sales and order count per status
db.orders.aggregate([
  { $group: { _id: "$status", orders: { $sum: 1 }, revenue: { $sum: "$total_amount" } } },
  { $sort: { revenue: -1 } }
]);

// (b) Best-selling books (copies sold), excluding cancelled orders
db.orders.aggregate([
  { $match: { status: { $ne: "CANCELLED" } } },
  { $unwind: "$items" },
  { $group: { _id: "$items.title", copies_sold: { $sum: "$items.quantity" },
              revenue: { $sum: { $multiply: ["$items.quantity", "$items.unit_price"] } } } },
  { $sort: { copies_sold: -1 } },
  { $limit: 5 }
]);

// (c) Spending per customer
db.orders.aggregate([
  { $group: { _id: "$customer_name", orders: { $sum: 1 }, total_spent: { $sum: "$total_amount" } } },
  { $sort: { total_spent: -1 } }
]);

// (d) Average price per category
db.books.aggregate([
  { $unwind: "$categories" },
  { $group: { _id: "$categories", avg_price: { $avg: "$price" }, books: { $sum: 1 } } },
  { $sort: { avg_price: -1 } }
]);
