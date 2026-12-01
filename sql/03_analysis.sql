-- L1. Customers of salespersons 9 and 50 (IDs only; discount rate covers all statuses)
SELECT salesperson_id, customer_id,
       count(DISTINCT order_id) FILTER (WHERE is_confirmed) AS confirmed_orders,
       count(DISTINCT order_id) FILTER (WHERE NOT is_confirmed) AS cancelled_orders,
       round(100.0 * (sum(value_at_list) - sum(revenue)) / nullif(sum(value_at_list), 0), 1) AS discount_rate_pct,
       count(*) FILTER (WHERE below_cost) AS below_cost_lines,
       sum(revenue) FILTER (WHERE is_confirmed) AS confirmed_revenue,
       sum(revenue) FILTER (WHERE NOT is_confirmed) AS cancelled_value
FROM analytics.v_sales_lines
WHERE salesperson_id IN (9, 50)
GROUP BY salesperson_id, customer_id
ORDER BY salesperson_id, customer_id;

-- L2. Discount depth: cancelled vs confirmed lines
SELECT is_confirmed, count(*) AS lines,
       round(100.0 * (sum(value_at_list) - sum(revenue)) / nullif(sum(value_at_list), 0), 1) AS discount_rate_pct,
       round(avg(discount_pct), 1) AS avg_line_discount
FROM analytics.v_sales_lines
GROUP BY is_confirmed;

-- L3. Category mix: salespersons 9 and 50 vs the rest (number of lines)
SELECT category,
       count(*) FILTER (WHERE salesperson_id IN (9, 50)) AS lines_9_50,
       count(*) FILTER (WHERE salesperson_id NOT IN (9, 50)) AS lines_others
FROM analytics.v_sales_lines
GROUP BY category ORDER BY category;