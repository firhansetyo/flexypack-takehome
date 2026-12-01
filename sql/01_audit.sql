-- 01_audit.sql : data audit (run one query at a time and record results in data_decisions.md)
-- Use IDs only. Do not pull customer names or salesperson logins into outputs.

-- A. Status distribution and time range (UTC)
SELECT state, count(*) AS orders, sum(amount_untaxed) AS untaxed,
       min(date_order) AS first_utc, max(date_order) AS last_utc
FROM odoo.sale_order GROUP BY state ORDER BY orders DESC;

-- B. Time range in WIB (UTC+7) and date anomalies
SELECT min((date_order AT TIME ZONE 'UTC') AT TIME ZONE 'Asia/Jakarta') AS first_wib,
       max((date_order AT TIME ZONE 'UTC') AT TIME ZONE 'Asia/Jakarta') AS last_wib,
       count(*) FILTER (WHERE write_date < create_date) AS write_before_create
FROM odoo.sale_order;

-- C. Duplicates
SELECT name, count(*) FROM odoo.sale_order GROUP BY name HAVING count(*) > 1;
SELECT name, city, count(*) FROM odoo.res_partner GROUP BY name, city HAVING count(*) > 1;

SELECT lower(trim(name)) AS norm_name, count(*) FROM odoo.res_partner GROUP BY 1 HAVING count(*) > 1;

-- D. Orphan or empty references
SELECT 'line without order' AS issue, count(*) FROM odoo.sale_order_line l
  LEFT JOIN odoo.sale_order o ON o.id = l.order_id WHERE o.id IS NULL
UNION ALL SELECT 'order without lines', count(*) FROM odoo.sale_order o
  LEFT JOIN odoo.sale_order_line l ON l.order_id = o.id WHERE l.id IS NULL
UNION ALL SELECT 'order without salesperson', count(*) FROM odoo.sale_order WHERE user_id IS NULL
UNION ALL SELECT 'line without product', count(*) FROM odoo.sale_order_line WHERE product_id IS NULL;

-- E. Header total vs sum of lines
SELECT o.id, o.amount_untaxed, sum(l.price_subtotal) AS lines_total
FROM odoo.sale_order o LEFT JOIN odoo.sale_order_line l ON l.order_id = o.id
GROUP BY o.id, o.amount_untaxed
HAVING abs(o.amount_untaxed - coalesce(sum(l.price_subtotal), 0)) > 1;

-- F. Line sanity checks
SELECT count(*) FILTER (WHERE discount < 0 OR discount > 100) AS bad_discount,
       count(*) FILTER (WHERE product_uom_qty <= 0) AS bad_qty,
       count(*) FILTER (WHERE price_unit <= 0) AS bad_price,
       count(*) FILTER (WHERE abs(price_subtotal - product_uom_qty * price_unit * (1 - discount / 100)) > 1) AS subtotal_mismatch
FROM odoo.sale_order_line;

-- G. Salesperson attribution
SELECT count(*) AS orders,
       count(*) FILTER (WHERE o.user_id IS DISTINCT FROM p.user_id) AS seller_differs_from_account_owner
FROM odoo.sale_order o JOIN odoo.res_partner p ON p.id = o.partner_id;

SELECT count(*) AS lines_with_different_salesman
FROM odoo.sale_order_line l JOIN odoo.sale_order o ON o.id = l.order_id
WHERE l.salesman_id IS DISTINCT FROM o.user_id;

SELECT u.id, u.active, count(o.id) AS orders
FROM odoo.res_users u LEFT JOIN odoo.sale_order o ON o.user_id = u.id
GROUP BY u.id, u.active ORDER BY u.id;

-- H. Product master data
SELECT count(*) FILTER (WHERE standard_price IS NULL OR standard_price = 0) AS missing_cost,
       count(*) FILTER (WHERE standard_price > list_price) AS cost_above_price,
       count(*) FILTER (WHERE NOT active) AS inactive
FROM odoo.product_template;

-- I. Currency and tax consistency
SELECT currency, count(*) AS orders, sum(amount_untaxed) AS untaxed
FROM odoo.sale_order GROUP BY currency;

SELECT count(*) AS total_mismatch
FROM odoo.sale_order
WHERE abs(amount_total - (amount_untaxed + amount_tax)) > 1;

-- J. Line status, units, and price vs list price and cost
SELECT l.state AS line_state, o.state AS order_state, count(*) AS lines
FROM odoo.sale_order_line l JOIN odoo.sale_order o ON o.id = l.order_id
GROUP BY 1, 2 ORDER BY 1, 2;

SELECT count(*) FILTER (WHERE l.product_uom IS DISTINCT FROM t.uom_name) AS unit_mismatch,
       count(*) FILTER (WHERE l.product_template_id IS DISTINCT FROM p.product_tmpl_id) AS template_mismatch,
       count(*) FILTER (WHERE l.price_unit < t.list_price) AS sold_below_list,
       count(*) FILTER (WHERE l.price_unit > t.list_price) AS sold_above_list,
       count(*) FILTER (WHERE l.price_subtotal < l.product_uom_qty * t.standard_price) AS below_cost
FROM odoo.sale_order_line l
JOIN odoo.product_product p ON p.id = l.product_id
JOIN odoo.product_template t ON t.id = p.product_tmpl_id;

-- K1. Below-cost lines by order status
SELECT o.state,
       count(*) AS lines_below_cost,
       sum(l.price_subtotal) AS revenue,
       sum(l.product_uom_qty * t.standard_price) AS cost,
       sum(l.price_subtotal - l.product_uom_qty * t.standard_price) AS margin
FROM odoo.sale_order_line l
JOIN odoo.sale_order o ON o.id = l.order_id
JOIN odoo.product_product p ON p.id = l.product_id
JOIN odoo.product_template t ON t.id = p.product_tmpl_id
WHERE l.price_subtotal < l.product_uom_qty * t.standard_price
GROUP BY o.state ORDER BY o.state;

-- K2. Discount levels: below-cost lines vs the rest
SELECT (l.price_subtotal < l.product_uom_qty * t.standard_price) AS below_cost,
       count(*) AS lines,
       round(avg(l.discount), 1) AS avg_discount,
       max(l.discount) AS max_discount
FROM odoo.sale_order_line l
JOIN odoo.product_product p ON p.id = l.product_id
JOIN odoo.product_template t ON t.id = p.product_tmpl_id
GROUP BY 1 ORDER BY 1;
