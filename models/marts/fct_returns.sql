-- Monthly return rate by product category and fulfillment distribution center.
-- Return rate definition:
--   items with status = 'Returned' / items with status IN ('Complete', 'Returned').
-- Distribution centers are reachable via products.distribution_center_id = distribution_centers.id.

SELECT
  DATE_TRUNC(DATE(oi.created_at), MONTH) AS order_month,
  dc.name AS distribution_center,
  p.category,
  COUNTIF(oi.status = 'Returned') AS returned_units,
  COUNTIF(oi.status IN ('Complete', 'Returned')) AS delivered_units,
  ROUND(
    SAFE_DIVIDE(
      COUNTIF(oi.status = 'Returned'),
      COUNTIF(oi.status IN ('Complete', 'Returned'))
    ) * 100,
    2
  ) AS return_rate_pct
FROM `blessingb.thelook.order_items` AS oi
INNER JOIN `blessingb.thelook.products` AS p
  ON oi.product_id = p.id
INNER JOIN `blessingb.thelook.distribution_centers` AS dc
  ON p.distribution_center_id = dc.id
WHERE oi.status IN ('Complete', 'Returned')
GROUP BY order_month, distribution_center, p.category
ORDER BY order_month DESC, returned_units DESC;
