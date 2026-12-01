const express = require('express');
const mysql = require('mysql2/promise');
const path = require('path');

const app = express();
const port = Number(process.env.PORT || 3000);

// 设置视图引擎
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'views'));
app.use(express.static(path.join(__dirname, 'public')));

// 添加中间件
app.use(express.urlencoded({ extended: true }));
app.use(express.json());

// 数据库连接池
const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  user: process.env.DB_USER || 'benebook',
  password: process.env.DB_PASSWORD || '', // 你的MySQL密码
  database: process.env.DB_NAME || 'benebook',
  waitForConnections: true,
  connectionLimit: 10
});

// 先导出pool，确保其他模块导入时能够使用
module.exports = { pool };

// 引入路由模块
const booksRouter = require('./routes/books');
const donorsRouter = require('./routes/donors');
const donationsRouter = require('./routes/donations');
const chatRouter = require('./routes/chat');

// 使用路由
app.get('/', async (req, res) => {
    try {
      const [books] = await pool.query('SELECT * FROM Book');
      res.render('index', { 
        title: 'Benebook - 书籍列表',
        books: books 
      });
    } catch (error) {
      console.error('获取书籍失败:', error);
      res.status(500).send('服务器错误: ' + error.message);
    }
  });
  
  app.use('/book', booksRouter);
  app.use('/donors', donorsRouter);
  app.use('/donations', donationsRouter);

// 其他路由
const rewardsRouter = require('./routes/rewards');
const redemptionsRouter = require('./routes/redemptions');

app.use('/rewards', rewardsRouter);
app.use('/redemptions', redemptionsRouter);
if (process.env.ENABLE_CHAT === 'true') app.use('/api/chat', chatRouter); // 添加聊天API路由

// 启动服务器（最后一步）
app.listen(port, process.env.HOST || '127.0.0.1', () => {
  console.log(`服务器已启动: http://localhost:${port}`);
});