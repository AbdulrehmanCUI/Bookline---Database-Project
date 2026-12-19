# Bookline API

This backend serves the frontend and exposes Oracle/MongoDB-backed API routes.

## Setup

1. Install Node.js with npm available.
2. In this folder run `npm install`.
3. Copy `.env.example` to `.env` and set the database values.
4. Add the `CUSTOMER_AUTH` table by rerunning the SQL build scripts.
5. Start the API with `npm start`.
6. Open `http://localhost:3000`.

The API includes:

- `GET /api/books`
- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/books` for admins
- `PUT /api/books/:isbn` for admins
- `DELETE /api/books/:isbn` for admins
- `GET /api/orders/:id`
- `GET /api/health`

The frontend currently retains its demo fallback when opened directly as a file. Use the API-served URL above for database-backed operation.
