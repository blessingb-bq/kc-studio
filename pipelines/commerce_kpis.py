"""Weekly commercial KPI queries for theLook e-commerce BigQuery dataset.

Source tables:
  - blessingb.thelook.orders
  - blessingb.thelook.order_items
  - blessingb.thelook.products
  - blessingb.thelook.users
  - blessingb.thelook.distribution_centers

Data quirks enforced by these queries:
  - Status values are title-case: Processing, Shipped, Complete, Returned, Cancelled.
  - A buyer is a distinct users.id with at least one Complete order.
  - users.country stores 'Brasil' (not 'Brazil') and includes both 'España' and 'Spain'.
  - users.email is not unique across customer accounts; always deduplicate on users.id.
"""

from __future__ import annotations

from dataclasses import dataclass

DATASET = "blessingb.thelook"


@dataclass(frozen=True)
class KpiQuery:
  name: str
  description: str
  sql: str


KPI_QUERIES: tuple[KpiQuery, ...] = (
    KpiQuery(
        name="revenue_by_traffic_source",
        description=(
            "Completed-order revenue, buyer count, and AOV by customer "
            "acquisition channel (users.traffic_source)."
        ),
        sql=f"""
SELECT
  u.traffic_source,
  COUNT(DISTINCT u.id) AS buyers,
  COUNT(DISTINCT oi.order_id) AS completed_orders,
  ROUND(SUM(oi.sale_price), 2) AS revenue_usd,
  ROUND(SAFE_DIVIDE(SUM(oi.sale_price), COUNT(DISTINCT oi.order_id)), 2) AS aov_usd
FROM `{DATASET}.order_items` AS oi
INNER JOIN `{DATASET}.users` AS u
  ON oi.user_id = u.id
WHERE oi.status = 'Complete'
GROUP BY u.traffic_source
ORDER BY revenue_usd DESC
""".strip(),
    ),
    KpiQuery(
        name="revenue_by_country_normalized",
        description=(
            "Completed-order revenue and active buyers by country, normalizing "
            "known source spelling variants (Brasil -> Brazil, España -> Spain)."
        ),
        sql=f"""
SELECT
  CASE u.country
    WHEN 'Brasil' THEN 'Brazil'
    WHEN 'España' THEN 'Spain'
    ELSE u.country
  END AS country,
  COUNT(DISTINCT u.id) AS buyers,
  ROUND(SUM(oi.sale_price), 2) AS revenue_usd
FROM `{DATASET}.order_items` AS oi
INNER JOIN `{DATASET}.users` AS u
  ON oi.user_id = u.id
WHERE oi.status = 'Complete'
GROUP BY country
ORDER BY revenue_usd DESC
""".strip(),
    ),
    KpiQuery(
        name="fulfillment_center_margin",
        description=(
            "Completed units, revenue, and gross margin across the ten US "
            "distribution centers."
        ),
        sql=f"""
SELECT
  dc.name AS distribution_center,
  COUNT(*) AS units_sold,
  ROUND(SUM(oi.sale_price), 2) AS revenue_usd,
  ROUND(SUM(oi.sale_price - p.cost), 2) AS gross_margin_usd
FROM `{DATASET}.order_items` AS oi
INNER JOIN `{DATASET}.products` AS p
  ON oi.product_id = p.id
INNER JOIN `{DATASET}.distribution_centers` AS dc
  ON p.distribution_center_id = dc.id
WHERE oi.status = 'Complete'
GROUP BY distribution_center
ORDER BY gross_margin_usd DESC
""".strip(),
    ),
)


if __name__ == "__main__":
  for q in KPI_QUERIES:
    print(f"-- {q.name}: {q.description}\n{q.sql};\n")
