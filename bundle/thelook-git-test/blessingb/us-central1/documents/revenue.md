---
type: Knowledge Base
title: "Revenue"
description: "Official calculation rules for Revenue, Completed Orders, AOV, and Gross Margin in theLook."
tags:
  - concept
extra:
  resource:
    parent: thelook-git-test/blessingb/us-central1/documents
---
# Revenue

## Definition
Revenue is the sum of unit sale prices in US dollars across completed order items. The dataset carries no tax or shipping charges.

## Calculation / SQL Rule
- **Revenue:** `SUM(order_items.sale_price)` where `order_items.status = 'Complete'`, dated by `order_items.created_at`.
- **Completed Orders:** `COUNT(DISTINCT order_items.order_id)` where `order_items.status = 'Complete'`.
- **Average Order Value (AOV):** `SAFE_DIVIDE(SUM(order_items.sale_price), COUNT(DISTINCT order_items.order_id))` over the same period for `status = 'Complete'`.
- **Gross Margin:** `SUM(order_items.sale_price - products.cost)` where `order_items.status = 'Complete'`.
- **Governing Tables:** [`blessingb.thelook.order_items`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/order_items.md), [`blessingb.thelook.products`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/products.md)

## Edge Cases & Exclusions
- Exclude `Cancelled`, `Returned`, `Processing`, and `Shipped` items from revenue and gross margin.
- Each row in `order_items` represents one unit sold; there is no quantity column.
