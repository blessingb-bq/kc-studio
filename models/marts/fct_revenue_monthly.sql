-- Monthly commercial revenue, completed orders, AOV, units sold, and gross margin.
-- Business rules (docs/commerce_metrics_sop.md):
--   * Revenue = SUM(order_items.sale_price) where status = 'Complete'.
--   * Completed orders = COUNT(DISTINCT order_id) where status = 'Complete'.
--   * AOV = Revenue / Completed orders.
--   * Gross margin = SUM(order_items.sale_price - products.cost) where status = 'Complete'.
--   * Cancelled, Returned, Processing, and Shipped items are excluded from revenue.

SELECT
  DATE_TRUNC(DATE(oi.created_at), MONTH) AS revenue_month,
  p.department,
  COUNT(DISTINCT oi.order_id) AS completed_orders,
  COUNT(*) AS units_sold,
  ROUND(SUM(oi.sale_price), 2) AS revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(oi.sale_price), COUNT(DISTINCT oi.order_id)), 2) AS aov_usd,
  ROUND(SUM(oi.sale_price - p.cost), 2) AS gross_margin_usd
FROM `blessingb.thelook.order_items` AS oi
INNER JOIN `blessingb.thelook.products` AS p
  ON oi.product_id = p.id
WHERE oi.status = 'Complete'
GROUP BY revenue_month, p.department
ORDER BY revenue_month DESC, p.department;
