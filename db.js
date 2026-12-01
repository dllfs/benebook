// db.js
const mysql = require('mysql2/promise');

// Database connection pool
const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  user: process.env.DB_USER || 'benebook',
  password: process.env.DB_PASSWORD || '', // Your MySQL password
  database: process.env.DB_NAME || 'benebook',
  waitForConnections: true,
  connectionLimit: 10
});

module.exports = { pool };