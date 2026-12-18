// Nạp .env khi chạy ở máy. Trên Railway không có file này, biến lấy từ tab Variables.
try {
  process.loadEnvFile(require('path').join(__dirname, '.env'));
} catch (err) {
  if (err.code !== 'ENOENT') throw err;
}
