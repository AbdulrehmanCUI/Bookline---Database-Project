Part VIII - Non-relational DBMS (MongoDB)

STATUS: IMPLEMENTED. The MongoDB submission is stored in the MongoDB_Submission folder.

What the question bank asks for (Part VIII, 10 marks):
  1. Create a MongoDB collection for one suitable part of the bookstore.
  2. Explain why a document model is useful for that part and how it
     differs from the relational design (19 Oracle tables).
  3. Insert sample documents.
  4. Show find, update and delete, plus at least one query that uses
     filtering or aggregation. Take screenshots of each.

Suggested design (a suggestion only; choose what you prefer):
  Collection "books": one document per book. It embeds the authors,
  categories and format details (printed: weight/pages, e-book: size/format)
  instead of the joins through book_author, book_category, printedbook
  and ebook. Or a collection "orders", where one document embeds its items,
  payment and delivery.

Use the same sample data as the SQL part so everything stays consistent:
  ../sql/03_sample_data.sql has the 30 books, 8 authors, 6 categories,
  12 orders and 26 order items. ../evidence/06_queries_output.txt shows
  query Q02 (books with authors and publishers), which is a good source
  for the book documents.

Included:
  - books.json, customers.json, authors.json and orders.json sample data.
  - insert_books.js for inserting all 30 embedded book documents.
  - queries.js demonstrating insert, find, sort, count, update, delete and aggregation.
  - import.bat for mongoimport and screenshots/MongoDB_Report.pdf evidence.

The attached report and screenshots are preserved from the submitted MongoDB work.
The final Word report should still be updated manually if the team wants Part VIII
to appear inside the combined report.

The question bank also allows Part VIII to be replaced by an
instructor-approved additional SQL task if MongoDB is not part of the
course. That needs the instructor's approval first.
