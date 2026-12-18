-- Bài 1
ALTER TABLE order_items 
ADD current_prices decimal(10,2);

UPDATE order_items ot
JOIN products p on p.id = ot.product_id
SET ot.current_prices = p.current_price;

SELECT ot.order_id, SUM(ot.current_prices * ot.quantity) total  
FROM order_items ot 
GROUP BY ot.order_id;

-- Bài 2

SELECT u.id, u.full_name, SUM(ot.current_prices * ot.quantity) total 
FROM users u
JOIN orders o on o.user_id = u.id
JOIN order_items ot on ot.order_id = o.id 
WHERE o.order_date >= '2026-01-01 00:00:00' 
    AND o.order_date < '2026-02-01 00:00:00'
    AND o.status = 'completed' 
    GROUP BY 
    u.id, 
    u.full_name
ORDER BY 
    total DESC
LIMIT 5;

-- Bài 3

SELECT u.id, u.full_name, COUNT(c.user_id) total 
FROM users u
JOIN comments c on c.user_id = u.id
WHERE c.created_at >= '2026-01-01 00:00:00' 
    AND c.created_at < '2026-02-01 00:00:00'
    GROUP BY 
    u.id, 
    u.full_name
ORDER BY 
    total DESC
LIMIT 5;

-- Bài 4

  SELECT p.id, p.name, COUNT(c.product_id) Total
  FROM products p
  LEFT JOIN comments c on c.product_id = p.id
  GROUP BY p.id, p.name
  ORDER BY 
    total DESC;

-- Bài 5

SELECT u.id, u.full_name, SUM(ot.current_prices * ot.quantity) total, 
(
SELECT SUM(ot2.current_prices * ot2.quantity) / COUNT(DISTINCT o2.user_id)
        FROM orders o2
        JOIN order_items ot2 ON o2.id = ot2.order_id
        WHERE o2.order_date >= '2026-01-01' 
          AND o2.order_date < '2026-02-01'
          AND o2.status = 'completed'
) muc_trung_binh
FROM users u
JOIN orders o on o.user_id = u.id
JOIN order_items ot on ot.order_id = o.id 
WHERE o.order_date >= '2026-01-01 00:00:00' 
    AND o.order_date < '2026-02-01 00:00:00'
    AND o.status = 'completed' 
    GROUP BY 
    u.id, 
    u.full_name
HAVING Total > muc_trung_binh;

-- Bài 6

SELECT p.category, p.name, SUM(oi.quantity) tong_so_luong
FROM products p
JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.category, p.name
HAVING SUM(oi.quantity) = (
    SELECT MAX(sub.tong_ban)
    FROM (
        SELECT p2.category, SUM(oi2.quantity) AS tong_ban
        FROM products p2
        JOIN order_items oi2 ON p2.id = oi2.product_id
        GROUP BY p2.id, p2.category
    ) sub
    WHERE sub.category = p.category
);

-- Bài 7

SELECT u.full_name ten_khach_hang,
(
        SELECT COUNT(*) 
        FROM orders o 
        WHERE o.user_id = u.id 
          AND o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01'
          AND o.status = 'completed'
) tong_so_don,
(
        SELECT SUM(ot.current_prices * ot.quantity)
        FROM orders o 
        JOIN order_items ot ON o.id = ot.order_id
        WHERE o.user_id = u.id 
          AND o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01'
          AND o.status = 'completed'
 ) tong_tien_chi,
(
        SELECT COUNT(*) 
        FROM comments c 
        WHERE c.user_id = u.id 
          AND c.created_at >= '2026-01-01' AND c.created_at < '2026-02-01'
) so_binh_luan,
 (
        SELECT SUM(ot.current_prices * ot.quantity) / COUNT(DISTINCT o.id)
        FROM orders o 
        JOIN order_items ot ON o.id = ot.order_id
        WHERE o.user_id = u.id 
          AND o.order_date >= '2026-01-01' AND o.order_date < '2026-02-01'
          AND o.status = 'completed'
) don_hang_trung_binh
FROM users u
ORDER BY tong_tien_chi DESC;

-- Bài 8

select p.id, p.name, p.current_price, p.category
from products p
left join order_items ot ON p.id = ot.product_id
where ot.product_id IS NULL;

-- Bài 9

SELECT DATE_FORMAT(o.order_date,'%m/%Y') thang_nam,
SUM(ot.current_prices * ot.quantity) tong_doanh_thu,
SUM(ot.current_prices * ot.quantity) / COUNT(DISTINCT o.id) gia_tri_don_trung_binh 
FROM orders o
JOIN order_items ot ON o.id = ot.order_id
WHERE o.status = 'completed'
GROUP BY 
    DATE_FORMAT(o.order_date, '%m/%Y'),
    YEAR(o.order_date),
    MONTH(o.order_date)
ORDER BY 
    YEAR(o.order_date), 
    MONTH(o.order_date);
    
    
 -- Bài 10
    
SELECT u.full_name ten_khach_hang, 
COUNT(DISTINCT o.id) so_don_hang, 
SUM(ot.current_prices * ot.quantity) tong_chi_tieu  
FROM users u
JOIN orders o ON u.id = o.user_id
JOIN order_items ot ON o.id = ot.order_id
WHERE o.order_date >= '2026-01-01 00:00:00' 
AND o.order_date < '2026-02-01 00:00:00'
AND o.status = 'completed'
GROUP BY u.id, u.full_name
HAVING so_don_hang > 2 AND tong_chi_tieu >= 30000000;

    