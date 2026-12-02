-- Staging model for theLook orders.
-- Grain: one row per order placed by a customer (PK: order_id).
-- Status values: Processing, Shipped, Complete, Cancelled, Returned.
-- Note: orders.created_at is the order placement timestamp; order_items.created_at
-- can differ from orders.created_at by up to four days.

SELECT
  o.order_id,
  o.user_id,
  o.status,
  o.gender,
  o.created_at AS ordered_at,
  o.shipped_at,
  o.delivered_at,
  o.returned_at,
  o.num_of_item,
  (o.status = 'Complete') AS is_completed_order,
  (o.status = 'Returned') AS is_returned_order
FROM `blessingb.thelook.orders` AS o;
