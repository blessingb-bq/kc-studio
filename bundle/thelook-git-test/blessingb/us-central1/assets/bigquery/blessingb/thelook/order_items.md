---
type: Table Context
title: "blessingb.thelook.order_items"
description: "One row per unit sold, holding unit sale price, product reference, and fulfillment status."
resource: "projects/blessingb/locations/us/entryGroups/@bigquery/entries/bigquery.googleapis.com/projects/blessingb/datasets/thelook/tables/order_items"
tags:
  - bigquery
  - table-context
extra:
  resource:
    parent: thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook
  aspects:
    dataplex-types.global.queries:
      userManaged: true
      queries:
        - description: "Monthly revenue in USD across completed order items, dated by order_items.created_at (docs/commerce_metrics_sop.md)."
          sql: |-
            SELECT
              DATE_TRUNC(DATE(created_at), MONTH) AS month,
              ROUND(SUM(sale_price), 2) AS revenue
            FROM `blessingb.thelook.order_items`
            WHERE status = 'Complete'
            GROUP BY month
            ORDER BY month
          source: USER
          sqlDialect: GOOGLE_SQL
---
# `blessingb.thelook.order_items`

## Table Overview & Grain
- **Physical Table:** `blessingb.thelook.order_items`
- **Primary Key / Grain:** `id` - one row per unit sold. An order with three units has three rows; there is no quantity column.

## Key Columns & Business Semantics

| Column | Type | Business Meaning & Rules |
| :--- | :--- | :--- |
| `id` | `INT64` | Line identifier. Primary key. |
| `order_id` | `INT64` | Joins to `orders.order_id`. |
| `user_id` | `INT64` | Same customer as the parent order. Joins to `users.id`. |
| `product_id` | `INT64` | Product sold. Joins to `products.id`. |
| `inventory_item_id` | `INT64` | The physical unit shipped. The `inventory_items` table is absent from this dataset; do not join to `products.id`. |
| `status` | `STRING` | Same title-case values as `orders.status`, always equal to the parent order's status. |
| `created_at` | `TIMESTAMP` | Line timestamp (UTC). Differs from `orders.created_at` by up to four days. |
| `shipped_at` | `TIMESTAMP` | Set when the item ships, otherwise null. |
| `delivered_at` | `TIMESTAMP` | Set when the item is delivered, otherwise null. |
| `returned_at` | `TIMESTAMP` | Set only when `status = 'Returned'`, otherwise null. |
| `sale_price` | `FLOAT64` | Price paid for this unit in USD. Equals `products.retail_price` in this copy. |

## Join Relationships
- Joins to [`orders`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/orders.md) on `order_items.order_id = orders.order_id` (many-to-one).
- Joins to [`products`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/products.md) on `order_items.product_id = products.id` (many-to-one).

## Querying Rules & Caveats
- Filter `status = 'Complete'` for Revenue, Completed orders, Units sold, and Gross margin (`docs/commerce_metrics_sop.md`).
- Never join `inventory_item_id` to `products.id`; `inventory_item_id` overlaps with `products.id` on 5.9% of rows and silently produces wrong joins (`models/staging/stg_order_items.sql`).
- **Related Concepts:** [`Revenue`](/thelook-git-test/blessingb/us-central1/documents/revenue.md), [`Order Status Lifecycle`](/thelook-git-test/blessingb/us-central1/documents/order-status-lifecycle.md)
