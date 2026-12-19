// Adds all 30 books. Run in MONGOSH while in your database (use Bookline).
db.books.deleteMany({});   // clears old data first so there are no duplicates
db.books.insertMany([
  {
    isbn: "9789690000011",
    title: "Database Systems Made Simple",
    edition: "2nd",
    price: 2400,
    publication_date: new Date("2024-03-10"),
    stock_quantity: 30,
    publisher: "Indus Publishing House",
    authors: [
      {
        name: "Sara Ahmed",
        country: "Pakistan"
      },
      {
        name: "Omar Raza",
        country: "Pakistan"
      }
    ],
    categories: [
      "Computer Science"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 820,
      page_count: 540
    }
  },
  {
    isbn: "9789690000028",
    title: "SQL for Beginners",
    edition: "1st",
    price: 1500,
    publication_date: new Date("2025-01-15"),
    stock_quantity: null,
    publisher: "Indus Publishing House",
    authors: [
      {
        name: "Sara Ahmed",
        country: "Pakistan"
      }
    ],
    categories: [
      "Computer Science"
    ],
    format: {
      type: "EBOOK",
      file_size_mb: 4.5,
      file_format: "PDF"
    }
  },
  {
    isbn: "9789690000035",
    title: "Advanced Oracle PL/SQL",
    edition: "1st",
    price: 3200,
    publication_date: new Date("2025-06-01"),
    stock_quantity: 15,
    publisher: "Margalla Press",
    authors: [
      {
        name: "Omar Raza",
        country: "Pakistan"
      }
    ],
    categories: [
      "Computer Science"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 950,
      page_count: 610
    }
  },
  {
    isbn: "9789690000042",
    title: "The River of Stars",
    edition: "1st",
    price: 1200,
    publication_date: new Date("2023-09-20"),
    stock_quantity: 25,
    publisher: "Harbor Light Press",
    authors: [
      {
        name: "Daniel Brooks",
        country: "United Kingdom"
      }
    ],
    categories: [
      "Fiction"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 400,
      page_count: 320
    }
  },
  {
    isbn: "9789690000059",
    title: "Whispers of the Valley",
    edition: "1st",
    price: 950,
    publication_date: new Date("2024-11-05"),
    stock_quantity: 20,
    publisher: "Margalla Press",
    authors: [
      {
        name: "Hina Qureshi",
        country: "Pakistan"
      }
    ],
    categories: [
      "Fiction"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 350,
      page_count: 280
    }
  },
  {
    isbn: "9789690000066",
    title: "Empires of the Silk Road",
    edition: "2nd",
    price: 2800,
    publication_date: new Date("2022-05-12"),
    stock_quantity: 10,
    publisher: "Harbor Light Press",
    authors: [
      {
        name: "Laura Bennett",
        country: "United Kingdom"
      }
    ],
    categories: [
      "History"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 700,
      page_count: 460
    }
  },
  {
    isbn: "9789690000073",
    title: "A Short History of the Indus",
    edition: "1st",
    price: 1800,
    publication_date: new Date("2024-02-01"),
    stock_quantity: null,
    publisher: "Indus Publishing House",
    authors: [
      {
        name: "Bilal Siddiqui",
        country: "Pakistan"
      }
    ],
    categories: [
      "History"
    ],
    format: {
      type: "EBOOK",
      file_size_mb: 6.2,
      file_format: "EPUB"
    }
  },
  {
    isbn: "9789690000080",
    title: "Physics Around Us",
    edition: "3rd",
    price: 2100,
    publication_date: new Date("2023-08-15"),
    stock_quantity: 18,
    publisher: "Blue Pine Media",
    authors: [
      {
        name: "Emily Carter",
        country: "United States"
      }
    ],
    categories: [
      "Science",
      "Children"
    ],
    format: {
      type: "PRINTED",
      weight_grams: 600,
      page_count: 380
    }
  },
  {
    isbn: "9789690000097",
    title: "Little Explorers",
    edition: "1st",
    price: 650,
    publication_date: new Date("2025-03-03"),
    stock_quantity: null,
    publisher: "Blue Pine Media",
    authors: [
      {
        name: "Emily Carter",
        country: "United States"
      },
      {
        name: "Laura Bennett",
        country: "United Kingdom"
      }
    ],
    categories: [
      "Children"
    ],
    format: {
      type: "EBOOK",
      file_size_mb: 12.8,
      file_format: "PDF"
    }
  },
  {
    isbn: "9789690000103",
    title: "Startup Basics",
    edition: "1st",
    price: 1700,
    publication_date: new Date("2025-07-19"),
    stock_quantity: null,
    publisher: "Blue Pine Media",
    authors: [
      {
        name: "Bilal Siddiqui",
        country: "Pakistan"
      },
      {
        name: "Daniel Brooks",
        country: "United Kingdom"
      }
    ],
    categories: [
      "Business",
      "Computer Science"
    ],
    format: {
      type: "EBOOK",
      file_size_mb: 3.1,
      file_format: "MOBI"
    }
  },
  {
    isbn: "9789690000110",
    title: "Midnight Train to Lahore",
    edition: "1st",
    price: 1100,
    publication_date: new Date("2025-10-01"),
    stock_quantity: 12,
    publisher: "Margalla Press",
    authors: [
      {
        name: "Hina Qureshi",
        country: "Pakistan"
      },
      {
        name: "Sara Ahmed",
        country: "Pakistan"
      }
    ],
    categories: [
      "Fiction"
    ],
    format: null
  },
  {
    isbn: "9789690000127",
    title: "Data Science with Python",
    edition: "1st",
    price: 2900,
    publication_date: new Date("2026-01-20"),
    stock_quantity: 8,
    publisher: "Margalla Press",
    authors: [
      {
        name: "Omar Raza",
        country: "Pakistan"
      }
    ],
    categories: [
      "Computer Science",
      "Science"
    ],
    format: null
  },
  {
    isbn: "9789690000134", title: "The Atlas of Algorithms", edition: "2nd", price: 2600,
    publication_date: new Date("2024-08-11"), stock_quantity: 14, publisher: "Margalla Press",
    authors: [{ name: "Omar Raza", country: "Pakistan" }], categories: ["Computer Science"],
    format: { type: "PRINTED", weight_grams: 720, page_count: 430 }
  },
  {
    isbn: "9789690000141", title: "Fundamentals of Web Design", edition: "1st", price: 2200,
    publication_date: new Date("2025-02-22"), stock_quantity: null, publisher: "Blue Pine Media",
    authors: [{ name: "Emily Carter", country: "United States" }], categories: ["Computer Science"],
    format: { type: "EBOOK", file_size_mb: 5.4, file_format: "PDF" }
  },
  {
    isbn: "9789690000158", title: "The Last Monsoon", edition: "1st", price: 1300,
    publication_date: new Date("2024-06-18"), stock_quantity: 22, publisher: "Harbor Light Press",
    authors: [{ name: "Sara Ahmed", country: "Pakistan" }], categories: ["Fiction"],
    format: { type: "PRINTED", weight_grams: 410, page_count: 300 }
  },
  {
    isbn: "9789690000165", title: "Principles of Management", edition: "3rd", price: 2300,
    publication_date: new Date("2023-04-10"), stock_quantity: null, publisher: "Blue Pine Media",
    authors: [{ name: "Bilal Siddiqui", country: "Pakistan" }], categories: ["Business"],
    format: { type: "EBOOK", file_size_mb: 4.8, file_format: "EPUB" }
  },
  {
    isbn: "9789690000172", title: "Stars Beyond Earth", edition: "1st", price: 1900,
    publication_date: new Date("2025-05-09"), stock_quantity: 16, publisher: "Blue Pine Media",
    authors: [{ name: "Emily Carter", country: "United States" }], categories: ["Science"],
    format: { type: "PRINTED", weight_grams: 520, page_count: 350 }
  },
  {
    isbn: "9789690000189", title: "The Lahore Chronicle", edition: "1st", price: 1750,
    publication_date: new Date("2022-10-01"), stock_quantity: 11, publisher: "Indus Publishing House",
    authors: [{ name: "Bilal Siddiqui", country: "Pakistan" }], categories: ["History"],
    format: { type: "PRINTED", weight_grams: 680, page_count: 410 }
  },
  {
    isbn: "9789690000196", title: "Python in Practice", edition: "2nd", price: 2700,
    publication_date: new Date("2026-02-14"), stock_quantity: null, publisher: "Margalla Press",
    authors: [{ name: "Omar Raza", country: "Pakistan" }], categories: ["Computer Science"],
    format: { type: "EBOOK", file_size_mb: 7.2, file_format: "MOBI" }
  },
  {
    isbn: "9789690000202", title: "Young Inventors Lab", edition: "1st", price: 850,
    publication_date: new Date("2024-09-03"), stock_quantity: null, publisher: "Blue Pine Media",
    authors: [{ name: "Laura Bennett", country: "United Kingdom" }], categories: ["Children"],
    format: { type: "EBOOK", file_size_mb: 8.5, file_format: "PDF" }
  },
  {
    isbn: "9789690000219", title: "Roads Through History", edition: "1st", price: 1600,
    publication_date: new Date("2023-11-12"), stock_quantity: 19, publisher: "Harbor Light Press",
    authors: [{ name: "Daniel Brooks", country: "United Kingdom" }], categories: ["History"],
    format: { type: "PRINTED", weight_grams: 460, page_count: 330 }
  },
  {
    isbn: "9789690000226", title: "The Entrepreneur's Path", edition: "1st", price: 1950,
    publication_date: new Date("2025-08-22"), stock_quantity: 13, publisher: "Crescent Academic",
    authors: [{ name: "Hina Qureshi", country: "Pakistan" }], categories: ["Business"],
    format: { type: "PRINTED", weight_grams: 500, page_count: 360 }
  },
  {
    isbn: "9789690000233", title: "Ocean of Numbers", edition: "1st", price: 1450,
    publication_date: new Date("2024-01-25"), stock_quantity: null, publisher: "Blue Pine Media",
    authors: [{ name: "Emily Carter", country: "United States" }], categories: ["Science"],
    format: { type: "EBOOK", file_size_mb: 6.1, file_format: "EPUB" }
  },
  {
    isbn: "9789690000240", title: "Tales from the North", edition: "1st", price: 1050,
    publication_date: new Date("2025-01-05"), stock_quantity: 24, publisher: "Margalla Press",
    authors: [{ name: "Hina Qureshi", country: "Pakistan" }], categories: ["Fiction"],
    format: { type: "PRINTED", weight_grams: 390, page_count: 290 }
  },
  {
    isbn: "9789690000257", title: "Secure Systems", edition: "1st", price: 3100,
    publication_date: new Date("2026-03-18"), stock_quantity: 9, publisher: "Margalla Press",
    authors: [{ name: "Omar Raza", country: "Pakistan" }], categories: ["Computer Science"],
    format: { type: "PRINTED", weight_grams: 800, page_count: 570 }
  },
  {
    isbn: "9789690000264", title: "The Little Astronomer", edition: "1st", price: 750,
    publication_date: new Date("2025-04-12"), stock_quantity: null, publisher: "Blue Pine Media",
    authors: [{ name: "Emily Carter", country: "United States" }], categories: ["Children"],
    format: { type: "EBOOK", file_size_mb: 9.3, file_format: "PDF" }
  },
  {
    isbn: "9789690000271", title: "Market Minds", edition: "2nd", price: 2100,
    publication_date: new Date("2024-12-01"), stock_quantity: null, publisher: "Crescent Academic",
    authors: [{ name: "Bilal Siddiqui", country: "Pakistan" }], categories: ["Business"],
    format: { type: "EBOOK", file_size_mb: 5.75, file_format: "MOBI" }
  },
  {
    isbn: "9789690000288", title: "Voices of the Indus", edition: "1st", price: 1550,
    publication_date: new Date("2023-07-07"), stock_quantity: 17, publisher: "Indus Publishing House",
    authors: [{ name: "Sara Ahmed", country: "Pakistan" }], categories: ["History"],
    format: { type: "PRINTED", weight_grams: 440, page_count: 315 }
  },
  {
    isbn: "9789690000295", title: "Computing for Everyone", edition: "1st", price: 1800,
    publication_date: new Date("2025-09-14"), stock_quantity: null, publisher: "Indus Publishing House",
    authors: [{ name: "Sara Ahmed", country: "Pakistan" }], categories: ["Computer Science"],
    format: { type: "EBOOK", file_size_mb: 4.25, file_format: "PDF" }
  },
  {
    isbn: "9789690000301", title: "The Hidden Garden", edition: "1st", price: 1150,
    publication_date: new Date("2024-11-19"), stock_quantity: 21, publisher: "Harbor Light Press",
    authors: [{ name: "Laura Bennett", country: "United Kingdom" }], categories: ["Fiction"],
    format: { type: "PRINTED", weight_grams: 360, page_count: 270 }
  }
]);
