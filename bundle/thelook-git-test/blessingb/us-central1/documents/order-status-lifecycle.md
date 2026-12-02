---
type: Knowledge Base
title: "Order Status Lifecycle"
description: "Authoritative order status values, state transitions, and return rate denominator rules."
tags:
  - concept
extra:
  resource:
    parent: thelook-git-test/blessingb/us-central1/documents
---
# Order Status Lifecycle

## Definition
Orders move through `Processing`, `Shipped`, and `Complete` on the normal fulfillment path. `Cancelled` orders never shipped. `Returned` orders were delivered and sent back, with `returned_at` populated.

## Calculation / SQL Rule
- **Valid `status` values:** `'Processing'`, `'Shipped'`, `'Complete'`, `'Cancelled'`, `'Returned'` (exact title-case).
- **Return Rate:** `SAFE_DIVIDE(COUNTIF(status = 'Returned'), COUNTIF(status IN ('Complete', 'Returned')))` over the same period.
- **Governing Tables:** [`blessingb.thelook.orders`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/orders.md), [`blessingb.thelook.order_items`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/order_items.md)

## Edge Cases & Exclusions
- An order and all of its `order_items` rows always carry the same `status`.
- `Cancelled`, `Processing`, and `Shipped` items are excluded from the return rate denominator.
