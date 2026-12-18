require('./env');
const fs = require('fs');
const path = require('path');
const express = require('express');
const mysql = require('mysql2/promise');

// Đọc file bài tập, tách theo dòng "-- Bài N", chỉ giữ các câu SELECT.
// ALTER/UPDATE của Bài 1 chỉ chạy một lần lúc dựng database, web không chạy lại.
function loadQueries() {
  const file = fs.readdirSync(__dirname).find((f) => /^day59.*\.sql$/.test(f));
  const parts = fs
    .readFileSync(path.join(__dirname, file), 'utf8')
    .split(/^\s*--\s*Bài\s+(\d+).*$/m);

  const queries = {};
  for (let i = 1; i < parts.length; i += 2) {
    queries[parts[i]] = parts[i + 1]
      .split(';')
      .map((s) => s.trim())
      .find((s) => /^select/i.test(s));
  }
  return queries;
}

const queries = loadQueries();
const pool = mysql.createPool({
  uri: process.env.DATABASE_URL || 'mysql://root@localhost:3306/ecommerce_practice',
  allowPublicKeyRetrieval: true, // MySQL 8+ trên Railway, kết nối nội bộ không TLS
});

const esc = (v) => String(v ?? '').replace(/&/g, '&amp;').replace(/</g, '&lt;');

const page = (content) => `<!doctype html>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Bài tập SQL - Day 59</title>
<style>
  body { font-family: sans-serif; margin: 24px; }
  nav a { display: inline-block; margin: 0 8px 8px 0; }
  pre { background: #f4f4f4; padding: 12px; overflow: auto; }
  table { border-collapse: collapse; }
  th, td { border: 1px solid #ccc; padding: 6px 10px; text-align: left; }
</style>
<h1>Bài tập SQL - Day 59</h1>
<nav>${Object.keys(queries).map((n) => `<a href="/bai/${n}">Bài ${n}</a>`).join('')}</nav>
${content}`;

const app = express();

app.get('/', (req, res) => res.send(page('<p>Chọn một bài để xem kết quả.</p>')));

app.get('/bai/:n', async (req, res) => {
  const sql = queries[req.params.n];
  if (!sql) return res.status(404).send(page('<p>Không có bài này.</p>'));

  try {
    const [rows, fields] = await pool.query(sql);
    const head = fields.map((f) => `<th>${esc(f.name)}</th>`).join('');
    const body = rows
      .map((r) => `<tr>${fields.map((f) => `<td>${esc(r[f.name])}</td>`).join('')}</tr>`)
      .join('');

    res.send(page(`<h2>Bài ${esc(req.params.n)}</h2>
<pre>${esc(sql)}</pre>
<p>${rows.length} dòng</p>
<table><tr>${head}</tr>${body}</table>`));
  } catch (err) {
    console.error(err);
    res.status(500).send(page('<p>Không chạy được câu truy vấn, xem log server.</p>'));
  }
});

if (require.main === module) {
  app.listen(process.env.PORT || 3000);
}

module.exports = { app, pool, queries };
