CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.v_sales_lines AS
SELECT
    l.id AS line_id,
    o.id AS order_id,
    o.user_id AS salesperson_id,
    o.partner_id AS customer_id,
    o.state AS order_state,
    (o.state IN ('sale', 'done')) AS is_confirmed,
    (o.date_order AT TIME ZONE 'UTC') AT TIME ZONE 'Asia/Jakarta' AS order_ts_wib,
    c.name AS category,
    p.id AS product_id,
    l.product_uom_qty AS qty,
    l.discount AS discount_pct,
    l.product_uom_qty * t.list_price AS value_at_list,
    l.price_subtotal AS revenue,
    l.product_uom_qty * t.standard_price AS cost,
    l.price_subtotal - l.product_uom_qty * t.standard_price AS margin,
    (l.price_subtotal < l.product_uom_qty * t.standard_price) AS below_cost
FROM odoo.sale_order_line l
JOIN odoo.sale_order o ON o.id = l.order_id
JOIN odoo.product_product p ON p.id = l.product_id
JOIN odoo.product_template t ON t.id = p.product_tmpl_id
LEFT JOIN odoo.product_category c ON c.id = t.categ_id;

SELECT order_state,
       count(DISTINCT order_id) AS orders,
       count(*) AS lines,
       sum(revenue) AS revenue,
       sum(margin) AS margin
FROM analytics.v_sales_lines
GROUP BY order_state ORDER BY order_state;

CREATE OR REPLACE VIEW analytics.v_salesperson_scorecard AS
SELECT
    salesperson_id,
    count(DISTINCT order_id) FILTER (WHERE is_confirmed) AS confirmed_orders,
    count(DISTINCT order_id) FILTER (WHERE NOT is_confirmed) AS cancelled_orders,
    count(DISTINCT customer_id) FILTER (WHERE is_confirmed) AS customers_served,
    sum(revenue) FILTER (WHERE is_confirmed) AS revenue,
    sum(margin)  FILTER (WHERE is_confirmed) AS margin,
    round(100.0 * sum(margin) FILTER (WHERE is_confirmed)
          / nullif(sum(revenue) FILTER (WHERE is_confirmed), 0), 1) AS margin_pct,
    round(100.0 * (sum(value_at_list) FILTER (WHERE is_confirmed)
                   - sum(revenue) FILTER (WHERE is_confirmed))
          / nullif(sum(value_at_list) FILTER (WHERE is_confirmed), 0), 1) AS discount_rate_pct,
    count(*) FILTER (WHERE is_confirmed AND below_cost) AS below_cost_lines,
    sum(revenue) FILTER (WHERE NOT is_confirmed) AS cancelled_value,
    round(100.0 * sum(revenue) FILTER (WHERE NOT is_confirmed)
          / nullif(sum(revenue), 0), 1) AS cancelled_value_pct
FROM analytics.v_sales_lines
GROUP BY salesperson_id;

SELECT * FROM analytics.v_salesperson_scorecard ORDER BY revenue DESC NULLS LAST;