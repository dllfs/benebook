# Benebook

A book-donation and reward-redemption application implemented by Luojia Ding for CSC3170. The application uses JavaScript, Express, EJS, and MySQL.

## Implementation

- Book catalog, donor records, and donation history.
- Relational tables, foreign keys, indexes, and database routines for donation points and rewards.
- Server-rendered pages and transaction-based database operations in the route handlers.
- An optional experimental chat interface. It is disabled by default.

Read `schema.sql` for the data model, `routes/donations.js` for donation handling, and `routes/rewards.js` and `routes/redemptions.js` for reward operations.

## Run locally

Use Node.js 20 or later and MySQL 8. Create a database named `benebook` and a local database user with the privileges needed to import its tables, triggers, and routines. Import the schema:

```sh
mysql -u YOUR_USER -p benebook < schema.sql
npm ci
```

Copy `.env.example` to `.env`, set your local database credentials, then run:

```sh
node --env-file=.env app.js
```

Open http://127.0.0.1:3000. The published schema retains configuration constants but contains no donor, donation, book, redemption, or letter records. Add local sample data through the application or SQL before exploring data-dependent pages.

## Scope

This is a local course-project prototype. It has no production authentication or authorization. The experimental chat route can execute generated database queries; do not enable it against personal or production data. Credentials are supplied through environment variables. Original database records and Git history are excluded from this publication.

The public snapshot has been prepared from the original project; database workflows have not been rerun in this environment.
