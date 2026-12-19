const cart = [];
const orders = {
  "1001": ["DELIVERED", "SwiftEx Couriers · SWX-100001"],
  "1002": ["DELIVERED", "Blue Line Logistics · BLL-200002"],
  "1007": ["DELIVERED", "CityLink Express · CLE-300007"],
  "1008": ["SHIPPED", "SwiftEx Couriers · SWX-100008"],
  "1009": ["IN TRANSIT", "Blue Line Logistics · BLL-200009"],
  "1010": ["CONFIRMED", "CityLink Express · Preparing shipment"],
  "1011": ["CONFIRMED", "SwiftEx Couriers · Preparing shipment"],
  "1012": ["PENDING", "Delivery has not been created yet"]
};
const additionalBooks = [
  ["The Atlas of Algorithms", "Omar Raza", "Margalla Press", "COMPUTER SCIENCE · PRINTED BOOK", "9789690000134", "14 in stock", 2600, "THE ATLAS", "ALGORITHMS"],
  ["Fundamentals of Web Design", "Emily Carter", "Blue Pine Media", "COMPUTER SCIENCE · EBOOK · PDF", "9789690000141", "Digital", 2200, "WEB DESIGN", "FUNDAMENTALS"],
  ["The Last Monsoon", "Sara Ahmed", "Harbor Light Press", "FICTION · PRINTED BOOK", "9789690000158", "22 in stock", 1300, "THE LAST", "MONSOON"],
  ["Principles of Management", "Bilal Siddiqui", "Blue Pine Media", "BUSINESS · EBOOK · EPUB", "9789690000165", "Digital", 2300, "PRINCIPLES", "MANAGEMENT"],
  ["Stars Beyond Earth", "Emily Carter", "Blue Pine Media", "SCIENCE · PRINTED BOOK", "9789690000172", "16 in stock", 1900, "STARS", "BEYOND EARTH"],
  ["The Lahore Chronicle", "Bilal Siddiqui", "Indus Publishing House", "HISTORY · PRINTED BOOK", "9789690000189", "11 in stock", 1750, "THE LAHORE", "CHRONICLE"],
  ["Python in Practice", "Omar Raza", "Margalla Press", "COMPUTER SCIENCE · EBOOK · MOBI", "9789690000196", "Digital", 2700, "PYTHON", "IN PRACTICE"],
  ["Young Inventors Lab", "Laura Bennett", "Blue Pine Media", "CHILDREN · EBOOK · PDF", "9789690000202", "Digital", 850, "YOUNG", "INVENTORS LAB"],
  ["Roads Through History", "Daniel Brooks", "Harbor Light Press", "HISTORY · PRINTED BOOK", "9789690000219", "19 in stock", 1600, "ROADS", "THROUGH HISTORY"],
  ["The Entrepreneur's Path", "Hina Qureshi", "Crescent Academic", "BUSINESS · PRINTED BOOK", "9789690000226", "13 in stock", 1950, "THE", "ENTREPRENEUR'S PATH"],
  ["Ocean of Numbers", "Emily Carter", "Blue Pine Media", "SCIENCE · EBOOK · EPUB", "9789690000233", "Digital", 1450, "OCEAN", "OF NUMBERS"],
  ["Tales from the North", "Hina Qureshi", "Margalla Press", "FICTION · PRINTED BOOK", "9789690000240", "24 in stock", 1050, "TALES", "FROM THE NORTH"],
  ["Secure Systems", "Omar Raza", "Margalla Press", "COMPUTER SCIENCE · PRINTED BOOK", "9789690000257", "9 in stock", 3100, "SECURE", "SYSTEMS"],
  ["The Little Astronomer", "Emily Carter", "Blue Pine Media", "CHILDREN · EBOOK · PDF", "9789690000264", "Digital", 750, "THE LITTLE", "ASTRONOMER"],
  ["Market Minds", "Bilal Siddiqui", "Crescent Academic", "BUSINESS · EBOOK · MOBI", "9789690000271", "Digital", 2100, "MARKET", "MINDS"],
  ["Voices of the Indus", "Sara Ahmed", "Indus Publishing House", "HISTORY · PRINTED BOOK", "9789690000288", "17 in stock", 1550, "VOICES", "OF THE INDUS"],
  ["Computing for Everyone", "Sara Ahmed", "Indus Publishing House", "COMPUTER SCIENCE · EBOOK · PDF", "9789690000295", "Digital", 1800, "COMPUTING", "FOR EVERYONE"],
  ["The Hidden Garden", "Laura Bennett", "Harbor Light Press", "FICTION · PRINTED BOOK", "9789690000301", "21 in stock", 1150, "THE HIDDEN", "GARDEN"]
];

const $ = (selector) => document.querySelector(selector);
const $$ = (selector) => [...document.querySelectorAll(selector)];
const API_BASE = window.location.protocol === "file:" ? "http://localhost:3000/api" : "/api";
async function apiRequest(path, options = {}) {
  const headers = { "Content-Type": "application/json", ...(options.headers || {}) };
  const token = sessionStorage.getItem("booklineToken");
  if (token) headers.Authorization = `Bearer ${token}`;
  const response = await fetch(`${API_BASE}${path}`, { ...options, headers });
  const data = await response.json().catch(() => ({}));
  if (!response.ok) throw new Error(data.error || `API request failed (${response.status})`);
  return data;
}
function saveApiSession(data) {
  if (data.token) sessionStorage.setItem("booklineToken", data.token);
}
let catalogueExpanded = false;

function renderAdditionalBooks() {
  const grid = $("#bookGrid");
  additionalBooks.forEach((book, index) => {
    const [title, author, publisher, category, isbn, availability, price, coverTop, coverBottom] = book;
    const card = document.createElement("article");
    card.className = "book-card catalog-extra";
    card.innerHTML = `<div class="cover cover-${["one", "two", "three"][index % 3]}"><span>${coverTop}<br /><b>${coverBottom}</b></span><small>${author.toUpperCase()}</small></div><div class="book-info"><p class="book-category">${category}</p><h3>${title}</h3><p class="author">${author} · ${publisher}</p><div class="book-meta"><span>ISBN ${isbn}</span><span>${availability}</span></div><div class="book-bottom"><strong>PKR ${price.toLocaleString()}</strong><button aria-label="Add ${title} to cart">+</button></div></div>`;
    grid.appendChild(card);
  });
}

function setCatalogueExpanded(expanded) {
  catalogueExpanded = expanded;
  $$(".book-card").slice(3).forEach((card) => {
    card.classList.add("catalog-extra");
    card.classList.toggle("is-visible", expanded);
  });
  $("#showAllButton").innerHTML = expanded ? 'Show featured books <span>↑</span>' : 'Show all 30 books <span>↓</span>';
}

function showToast(message) {
  const toast = $("#toast");
  toast.textContent = message;
  toast.classList.add("visible");
  window.clearTimeout(showToast.timer);
  showToast.timer = window.setTimeout(() => toast.classList.remove("visible"), 2600);
}

function renderCart() {
  const target = $("#cartItems");
  const count = cart.reduce((sum, item) => sum + item.quantity, 0);
  $(".cart-button span").textContent = count;
  if (!cart.length) {
    target.innerHTML = '<p class="empty-cart">Your cart is empty.</p>';
  } else {
    target.innerHTML = cart.map((item, index) => `<div class="cart-item"><div><strong>${item.title}</strong><small>${item.quantity} × PKR ${item.price.toLocaleString()}</small></div><button data-remove="${index}" aria-label="Remove ${item.title}">×</button></div>`).join("");
  }
  const total = cart.reduce((sum, item) => sum + item.price * item.quantity, 0);
  $("#cartTotal").textContent = `PKR ${total.toLocaleString()}`;
  $$('[data-remove]').forEach((button) => button.addEventListener("click", () => {
    cart.splice(Number(button.dataset.remove), 1);
    renderCart();
  }));
}

function addToCart(button) {
  const card = button.closest(".book-card");
  const title = card.querySelector("h3").textContent;
  const price = Number(card.querySelector(".book-bottom strong").textContent.replace(/[^0-9]/g, ""));
  const existing = cart.find((item) => item.title === title);
  if (existing) existing.quantity += 1;
  else cart.push({ title, price, quantity: 1 });
  renderCart();
  showToast(`${title} added to your cart.`);
}

function refreshCatalogueButton() {
  const total = $$(".book-card").length;
  $("#showAllButton").innerHTML = catalogueExpanded ? 'Show featured books <span>↑</span>' : `Show all ${total} books <span>↓</span>`;
}

function findBookCard(isbn) {
  return $$(".book-card").find((card) => card.querySelector(".book-meta span").textContent.includes(isbn));
}

async function loadCatalogueFromApi() {
  try {
    const books = await apiRequest("/books");
    books.forEach((book) => {
      const isbn = book.isbn || book.ISBN;
      const card = findBookCard(isbn);
      if (!card) return;
      const title = book.title || book.TITLE;
      const price = book.price ?? book.PRICE;
      const stock = book.stock_quantity ?? book.STOCK_QUANTITY;
      if (title) { card.querySelector("h3").textContent = title; }
      if (price !== undefined && price !== null) card.querySelector(".book-bottom strong").textContent = `PKR ${Number(price).toLocaleString()}`;
      if (stock !== undefined) card.querySelector(".book-meta span:last-child").textContent = stock === null ? "Digital" : `${stock} in stock`;
    });
    document.body.dataset.apiConnected = "true";
  } catch (_) {
    document.body.dataset.apiConnected = "false";
  }
}

function refreshAdminList() {
  const list = $("#adminBookList");
  list.innerHTML = $$(".book-card").map((card) => {
    const title = card.querySelector("h3").textContent;
    const isbn = card.querySelector(".book-meta span").textContent.replace("ISBN ", "");
    return `<div class="admin-book-row"><div><strong>${title}</strong><small>${isbn}</small></div><div><button class="admin-edit" data-isbn="${isbn}">Edit</button><button class="admin-delete" data-isbn="${isbn}">Delete</button></div></div>`;
  }).join("");
  $$(".admin-edit").forEach((button) => button.addEventListener("click", () => {
    const card = findBookCard(button.dataset.isbn);
    $("#adminOriginalIsbn").value = button.dataset.isbn;
    $("#adminIsbn").value = button.dataset.isbn;
    $("#adminIsbn").disabled = true;
    $("#adminBookTitle").value = card.querySelector("h3").textContent;
    $("#adminAuthor").value = card.querySelector(".author").textContent.split(" · ")[0];
    $("#adminPrice").value = card.querySelector(".book-bottom strong").textContent.replace(/[^0-9]/g, "");
    $("#adminStock").value = card.querySelector(".book-meta span:last-child").textContent.includes("stock") ? card.querySelector(".book-meta span:last-child").textContent.replace(/[^0-9]/g, "") : "";
    $("#adminCategory").value = card.querySelector(".book-category").textContent.split(" · ")[0];
    $("#adminPublisher").value = card.querySelector(".author").textContent.split(" · ").slice(-1)[0];
    $("#adminPanel").scrollIntoView({ behavior: "smooth", block: "start" });
    window.setTimeout(() => $("#adminBookTitle").focus(), 250);
  }));
  $$(".admin-delete").forEach((button) => button.addEventListener("click", async () => {
    if (sessionStorage.getItem("booklineToken")) {
      try { await apiRequest(`/books/${encodeURIComponent(button.dataset.isbn)}`, { method: "DELETE" }); }
      catch (error) { showToast(error.message); return; }
    }
    const card = findBookCard(button.dataset.isbn);
    if (card) card.remove();
    refreshAdminList();
    refreshCatalogueButton();
    showToast("Book removed from the demo catalogue.");
  }));
}

function createAdminCard(isbn, title, author, price, stock, category, publisher) {
  const card = document.createElement("article");
  card.className = "book-card catalog-extra is-visible";
  card.innerHTML = `<div class="cover cover-one"><span>${title.toUpperCase()}</span><small>${author.toUpperCase()}</small></div><div class="book-info"><p class="book-category">${category} · PRINTED BOOK</p><h3>${title}</h3><p class="author">${author} · ${publisher}</p><div class="book-meta"><span>ISBN ${isbn}</span><span>${stock === "" ? "Digital" : `${stock} in stock`}</span></div><div class="book-bottom"><strong>PKR ${Number(price).toLocaleString()}</strong><button aria-label="Add ${title} to cart">+</button></div></div>`;
  return card;
}

renderAdditionalBooks();
setCatalogueExpanded(false);
loadCatalogueFromApi();
$("#bookGrid").addEventListener("click", (event) => {
  const button = event.target.closest(".book-bottom button");
  if (button) addToCart(button);
});
$("#showAllButton").addEventListener("click", () => setCatalogueExpanded(!catalogueExpanded));
$("#cartToggle").addEventListener("click", () => { $("#cartDrawer").classList.add("open"); $("#cartDrawer").setAttribute("aria-hidden", "false"); });
$("#closeCart").addEventListener("click", () => { $("#cartDrawer").classList.remove("open"); $("#cartDrawer").setAttribute("aria-hidden", "true"); });
$("#checkoutButton").addEventListener("click", () => showToast(cart.length ? "Checkout will connect to ORDERS and PAYMENT." : "Add a book before checking out."));

$("#searchToggle").addEventListener("click", () => {
  const panel = $("#searchPanel");
  panel.hidden = !panel.hidden;
  if (!panel.hidden) $("#searchInput").focus();
});
$("#searchInput").addEventListener("input", (event) => filterBooks(event.target.value));
function filterBooks(query) {
  const text = query.trim().toLowerCase();
  if (text) setCatalogueExpanded(true);
  $$(".book-card").forEach((card) => { card.hidden = Boolean(text) && !card.textContent.toLowerCase().includes(text); });
}
$$('[data-filter]').forEach((link) => link.addEventListener("click", () => {
  filterBooks(link.dataset.filter);
  $("#searchPanel").hidden = false;
  $("#searchInput").value = link.dataset.filter;
}));

$("#trackButton").addEventListener("click", async () => {
  const id = $("#orderInput").value.trim();
  try {
    const order = await apiRequest(`/orders/${encodeURIComponent(id)}`);
    const status = order.STATUS || order.status || "FOUND";
    const courier = order.COURIER_NAME || order.courier_name || "Delivery record found";
    const tracking = order.TRACKING_NUMBER || order.tracking_number;
    $("#statusLine").innerHTML = `<span class="status-dot"></span><strong>${status}</strong><span>${courier}${tracking ? ` · ${tracking}` : ""}</span>`;
    return;
  } catch (_) {
    // Use the sample order map when the API is offline.
  }
  const result = orders[id];
  const line = $("#statusLine");
  if (!result) {
    line.innerHTML = '<span class="status-dot warning"></span><strong>NOT FOUND</strong><span>No sample order matches that number.</span>';
    return;
  }
  line.innerHTML = `<span class="status-dot"></span><strong>${result[0]}</strong><span>${result[1]}</span>`;
});

$("#signInButton").addEventListener("click", () => {
  if ($("#signInButton").dataset.admin === "true") {
    refreshAdminList();
    $("#adminBackdrop").hidden = false;
  } else if ($("#signInButton").dataset.role === "user") {
    const account = JSON.parse(localStorage.getItem("booklineAccount") || "null");
    if (account) {
      $("#profileFirstName").value = account.firstName;
      $("#profileLastName").value = account.lastName;
      $("#profileEmail").value = account.email;
      $("#accountBackdrop").hidden = false;
    }
  } else {
    $("#modalBackdrop").hidden = false;
  }
});
$("#closeModal").addEventListener("click", () => { $("#modalBackdrop").hidden = true; });
$("#modalBackdrop").addEventListener("click", (event) => { if (event.target.id === "modalBackdrop") event.currentTarget.hidden = true; });
$("#signInForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const email = $("#signInEmail").value.trim().toLowerCase();
  const password = $("#signInPassword").value;
  try {
    const apiUser = await apiRequest("/auth/login", { method: "POST", body: JSON.stringify({ email, password }) });
    saveApiSession(apiUser);
    $("#modalBackdrop").hidden = true;
    if (apiUser.role === "admin") {
      $("#signInButton").textContent = "Admin panel";
      $("#signInButton").dataset.admin = "true";
      refreshAdminList();
      $("#adminBackdrop").hidden = false;
      showToast("Admin mode enabled.");
    } else {
      $("#signInButton").textContent = "My account";
      $("#signInButton").dataset.role = "user";
      localStorage.setItem("booklineAccount", JSON.stringify({ firstName: apiUser.firstName, lastName: apiUser.lastName, email: apiUser.email }));
      showToast(`Welcome back, ${apiUser.firstName}.`);
    }
    return;
  } catch (_) {
    // Use the browser-only demo account when the API is offline.
  }
  $("#modalBackdrop").hidden = true;
  if (email === "admin@bookline.local" && password === "bookline-admin") {
    $("#signInButton").textContent = "Admin panel";
    $("#signInButton").dataset.admin = "true";
    refreshAdminList();
    $("#adminBackdrop").hidden = false;
    showToast("Admin mode enabled for this demo session.");
  } else {
    const account = JSON.parse(localStorage.getItem("booklineAccount") || "null");
    if (account && account.email === email && account.password === password) {
      $("#signInButton").textContent = "My account";
      $("#signInButton").dataset.role = "user";
      showToast(`Welcome back, ${account.firstName}.`);
    } else {
      showToast("Account details were not recognized. Create an account or try again.");
    }
  }
});
$("#closeAdmin").addEventListener("click", () => { $("#adminBackdrop").hidden = true; });
$("#adminBackdrop").addEventListener("click", (event) => { if (event.target.id === "adminBackdrop") event.currentTarget.hidden = true; });
$("#signOutButton").addEventListener("click", () => {
  $("#adminBackdrop").hidden = true;
  sessionStorage.removeItem("booklineToken");
  $("#signInButton").textContent = "Sign in";
  delete $("#signInButton").dataset.admin;
  delete $("#signInButton").dataset.role;
  showToast("You have been signed out.");
});
$("#closeAccount").addEventListener("click", () => { $("#accountBackdrop").hidden = true; });
$("#accountBackdrop").addEventListener("click", (event) => { if (event.target.id === "accountBackdrop") event.currentTarget.hidden = true; });
$("#accountSignOut").addEventListener("click", () => {
  $("#accountBackdrop").hidden = true;
  sessionStorage.removeItem("booklineToken");
  $("#signInButton").textContent = "Sign in";
  delete $("#signInButton").dataset.role;
  showToast("You have been signed out.");
});
$("#profileForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const account = JSON.parse(localStorage.getItem("booklineAccount") || "{}");
  account.firstName = $("#profileFirstName").value.trim();
  account.lastName = $("#profileLastName").value.trim();
  account.email = $("#profileEmail").value.trim().toLowerCase();
  try { await apiRequest("/account", { method: "PUT", body: JSON.stringify({ firstName: account.firstName, lastName: account.lastName, email: account.email }) }); } catch (_) { /* keep demo fallback */ }
  localStorage.setItem("booklineAccount", JSON.stringify(account));
  $("#accountBackdrop").hidden = true;
  showToast("Account details updated.");
});
$("#clearAdminForm").addEventListener("click", () => { $("#adminBookForm").reset(); $("#adminOriginalIsbn").value = ""; $("#adminIsbn").disabled = false; });
$("#adminBookForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const originalIsbn = $("#adminOriginalIsbn").value.trim();
  const isbn = $("#adminIsbn").value.trim();
  const title = $("#adminBookTitle").value.trim();
  const author = $("#adminAuthor").value.trim();
  const price = $("#adminPrice").value;
  const stock = $("#adminStock").value.trim();
  const category = $("#adminCategory").value.trim();
  const publisher = $("#adminPublisher").value.trim();
  const publisherIds = { "Indus Publishing House": 1, "Margalla Press": 2, "Harbor Light Press": 3, "Blue Pine Media": 4, "Crescent Academic": 5 };
  const categoryIds = { Fiction: 1, "Computer Science": 2, History: 3, Science: 4, Children: 5, Business: 6 };
  if (!originalIsbn && findBookCard(isbn)) {
    showToast("A book with that ISBN already exists.");
    return;
  }
  let card = originalIsbn ? findBookCard(originalIsbn) : null;
  const previous = card ? {
    title: card.querySelector("h3").textContent,
    category: card.querySelector(".book-category").textContent,
    author: card.querySelector(".author").textContent,
    isbn: card.querySelector(".book-meta span:first-child").textContent,
    stock: card.querySelector(".book-meta span:last-child").textContent,
    price: card.querySelector(".book-bottom strong").textContent
  } : null;
  if (!card) {
    card = createAdminCard(isbn, title, author, price, stock, category, publisher);
    $("#bookGrid").appendChild(card);
    setCatalogueExpanded(true);
  } else {
    card.querySelector("h3").textContent = title;
    card.querySelector(".book-category").textContent = `${category} · PRINTED BOOK`;
    card.querySelector(".author").textContent = `${author} · ${publisher}`;
    card.querySelector(".book-meta span:first-child").textContent = `ISBN ${isbn}`;
    card.querySelector(".book-meta span:last-child").textContent = stock === "" ? "Digital" : `${stock} in stock`;
    card.querySelector(".book-bottom strong").textContent = `PKR ${Number(price).toLocaleString()}`;
  }
  if (sessionStorage.getItem("booklineToken")) try {
    const payload = { isbn, title, authorName: author, price: Number(price), stockQuantity: stock, publisherName: publisher, categoryName: category, publisherId: publisherIds[publisher] || 1, categoryId: categoryIds[category] || 1 };
    if (originalIsbn) await apiRequest(`/books/${encodeURIComponent(originalIsbn)}`, { method: "PUT", body: JSON.stringify(payload) });
    else await apiRequest("/books", { method: "POST", body: JSON.stringify(payload) });
  } catch (error) {
    if (previous) {
      card.querySelector("h3").textContent = previous.title;
      card.querySelector(".book-category").textContent = previous.category;
      card.querySelector(".author").textContent = previous.author;
      card.querySelector(".book-meta span:first-child").textContent = previous.isbn;
      card.querySelector(".book-meta span:last-child").textContent = previous.stock;
      card.querySelector(".book-bottom strong").textContent = previous.price;
    } else if (card) card.remove();
    refreshAdminList();
    refreshCatalogueButton();
    showToast(error.message);
    return;
  }
  $("#adminBookForm").reset();
  $("#adminOriginalIsbn").value = "";
  $("#adminIsbn").disabled = false;
  refreshAdminList();
  refreshCatalogueButton();
  showToast(originalIsbn ? "Book updated in the demo catalogue." : "Book added to the demo catalogue.");
});

$("#createAccountButton").addEventListener("click", () => {
  const form = $("#accountForm");
  form.hidden = !form.hidden;
  $("#signInForm").hidden = !form.hidden;
  $("#createAccountButton").textContent = form.hidden ? "Create a Bookline account" : "Back to sign in";
});
$("#accountForm").addEventListener("submit", async (event) => {
  event.preventDefault();
  const account = {
    firstName: $("#accountFirstName").value.trim(),
    lastName: $("#accountLastName").value.trim(),
    email: $("#accountEmail").value.trim().toLowerCase(),
    password: $("#accountPassword").value
  };
  try { await apiRequest("/auth/register", { method: "POST", body: JSON.stringify(account) }); } catch (_) { /* keep demo fallback */ }
  localStorage.setItem("booklineAccount", JSON.stringify(account));
  $("#accountForm").reset();
  $("#accountForm").hidden = true;
  $("#signInForm").hidden = false;
  $("#createAccountButton").textContent = "Create a Bookline account";
  $("#modalBackdrop").hidden = true;
  showToast("Account created. You can now sign in.");
});

renderCart();
