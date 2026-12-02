---
type: Knowledge Base Root
title: "theLook E-Commerce Analytics - Agent Router"
description: "Entry point for data agents using the theLook E-Commerce Analytics context set."
---
# theLook E-Commerce Analytics

Authoritative schema context, metric rules, and reusable queries for theLook online clothing retailer tables in `blessingb.thelook` (amounts in USD, timestamps in UTC).

Table relationships: `order_items.order_id` -> `orders.order_id` (many-to-one) and `order_items.product_id` -> `products.id` (many-to-one). Every order item has a matching order and product, so inner joins preserve all rows.

## Contents

| Entry | Summary |
| :--- | :--- |
| [Data Assets](/thelook-git-test/blessingb/us-central1/assets.md) | Curated BigQuery dataset and table context documents |
| [Business Documents & Concepts](/thelook-git-test/blessingb/us-central1/documents.md) | Authoritative metric definitions and order status rules |
| [Revenue and Gross Margin by Department and Year](/thelook-git-test/blessingb/us-central1/query-context/templates/revenue-by-department-and-year.md) | Completed-order revenue, completed orders, and gross margin by category for a department and year |
