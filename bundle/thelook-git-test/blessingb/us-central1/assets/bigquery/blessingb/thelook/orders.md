---
type: Table Context
title: "blessingb.thelook.orders"
description: "One row per order placed by a customer, tracking order status and fulfillment timestamps."
resource: "projects/blessingb/locations/us/entryGroups/@bigquery/entries/bigquery.googleapis.com/projects/blessingb/datasets/thelook/tables/orders"
tags:
  - bigquery
  - table-context
extra:
  resource:
    parent: thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook
---
# `blessingb.thelook.orders`

## Table Overview & Grain
- **Physical Table:** `blessingb.thelook.orders`
- **Primary Key / Grain:** `order_id` - one row per order placed by a customer.

## Key Columns & Business Semantics

| Column | Type | Business Meaning & Rules |
| :--- | :--- | :--- |
| `order_id` | `INT64` | Order identifier. Primary key. |
| `user_id` | `INT64` | Customer who placed the order. Joins to `users.id`. |
| `status` | `STRING` | Title-case status: `Processing`, `Shipped`, `Complete`, `Cancelled`, or `Returned`. |
| `gender` | `STRING` | Customer gender, copied from `users.gender`. |
| `created_at` | `TIMESTAMP` | When the order was placed (UTC). |
| `shipped_at` | `TIMESTAMP` | Set when the order ships, otherwise null. |
| `delivered_at` | `TIMESTAMP` | Set when the order is delivered, otherwise null. |
| `returned_at` | `TIMESTAMP` | Set when the order is returned, otherwise null. |
| `num_of_item` | `INT64` | Number of units in the order. Equals the count of `order_items` rows for the order. |

## Join Relationships
- Joins to [`order_items`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/order_items.md) on `orders.order_id = order_items.order_id` (one-to-many).

## Querying Rules & Caveats
- Status values are strictly title-case (`Complete`, not `Completed`); an order and all of its `order_items` rows carry the same status (`docs/commerce_metrics_sop.md`).
- **Related Concepts:** [`Order Status Lifecycle`](/thelook-git-test/blessingb/us-central1/documents/order-status-lifecycle.md), [`Revenue`](/thelook-git-test/blessingb/us-central1/documents/revenue.md)
