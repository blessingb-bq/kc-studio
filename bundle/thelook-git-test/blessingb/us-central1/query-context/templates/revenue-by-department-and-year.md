---
type: Query Template
title: "Revenue and Gross Margin by Department and Year"
description: "Computes completed-order revenue, completed orders, units sold, and gross margin by product category for a given department and year."
tags:
  - query-template
extra:
  type: projects/dataplex-types/locations/global/entryTypes/query-template
  aspects:
    dataplex-types.global.query-template:
      nlQuery: "What were completed-order revenue, completed orders, units sold, and gross margin by product category for the @department department in @year?"
      query: |-
        SELECT
          p.category,
          COUNT(DISTINCT oi.order_id) AS completed_orders,
          COUNT(*) AS units_sold,
          ROUND(SUM(oi.sale_price), 2) AS revenue_usd,
          ROUND(SUM(oi.sale_price - p.cost), 2) AS gross_margin_usd
        FROM `blessingb.thelook.order_items` AS oi
        INNER JOIN `blessingb.thelook.products` AS p
          ON oi.product_id = p.id
        WHERE oi.status = 'Complete'
          AND p.department = @department
          AND EXTRACT(YEAR FROM oi.created_at) = @year
        GROUP BY p.category
        ORDER BY revenue_usd DESC
      intent: "Calculates category-level revenue, completed orders, units sold, and gross margin for completed order items filtered by department and calendar year."
      sourceType: BIGQUERY
      sourceDialect: GOOGLE_SQL
      parameters:
        - name: department
          type: STRING
          description: "Product department value from products.department ('Men' or 'Women')."
          sampleValues:
            - "Women"
            - "Men"
        - name: year
          type: NUMBER
          description: "Four-digit calendar year matched against EXTRACT(YEAR FROM order_items.created_at)."
          sampleValues:
            - "2025"
            - "2024"
---
# Revenue and Gross Margin by Department and Year

- **Question (`nlQuery`):** What were completed-order revenue, completed orders, units sold, and gross margin by product category for the `@department` department in `@year`?
- **Intent:** Calculates category-level revenue, completed orders, units sold, and gross margin for `status = 'Complete'` items filtered by `products.department` and calendar year.
- **Source Tables:** [`blessingb.thelook.order_items`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/order_items.md), [`blessingb.thelook.products`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/products.md)
