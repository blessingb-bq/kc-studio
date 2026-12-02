-- Staging model for theLook order_items joined to products.
-- Grain: one row per unit sold (PK: id). There is no quantity column.
-- Caveat: Always join to products on order_items.product_id = products.id.
-- Do not join on inventory_item_id; inventory_items is absent from this dataset
-- and inventory_item_id collides with products.id on 5.9% of rows.

SELECT
  oi.id AS order_item_id,
  oi.order_id,
  oi.user_id,
  oi.product_id,
  oi.status,
  oi.created_at AS item_created_at,
  oi.shipped_at,
  oi.delivered_at,
  oi.returned_at,
  oi.sale_price,
  p.name AS product_name,
  p.brand,
  p.category,
  p.department,
  p.cost AS unit_cost,
  (oi.sale_price - p.cost) AS unit_gross_margin,
  p.distribution_center_id
FROM `blessingb.thelook.order_items` AS oi
INNER JOIN `blessingb.thelook.products` AS p
  ON oi.product_id = p.id;
