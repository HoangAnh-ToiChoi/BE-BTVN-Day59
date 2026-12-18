// Chạy trước server: nạp dữ liệu mẫu + ALTER/UPDATE của Bài 1, chỉ khi database chưa có.
require('./env');
const fs = require('fs');
const path = require('path');
const mysql = require('mysql2/promise');

const read = (name) => fs.readFileSync(path.join(__dirname, name), 'utf8');

async function seed() {
  const url = new URL(process.env.DATABASE_URL || 'mysql://root@localhost:3306/ecommerce_practice');
  url.pathname = ''; // database có thể chưa tồn tại
  const conn = await mysql.createConnection({ uri: url.href, multipleStatements: true, charset: 'utf8mb4', allowPublicKeyRetrieval: true });

  try {
    const [done] = await conn.query(
      `SELECT 1 FROM information_schema.columns
       WHERE table_schema = 'ecommerce_practice' AND table_name = 'order_items' AND column_name = 'current_prices'`
    );
    if (done.length) return console.log('Database đã có dữ liệu, bỏ qua.');

    await conn.query(read('ecommerce_practice.sql'));

    const file = fs.readdirSync(__dirname).find((f) => /^day59.*\.sql$/.test(f));
    const bai1 = read(file).split(/^\s*--\s*Bài\s+\d+.*$/m)[1];
    for (const sql of bai1.split(';').map((s) => s.trim()).filter((s) => /^(alter|update)/i.test(s))) {
      await conn.query(sql);
    }
    console.log('Đã nạp dữ liệu.');
  } finally {
    await conn.end();
  }
}

seed().catch((err) => {
  console.error(err);
  process.exit(1);
});
