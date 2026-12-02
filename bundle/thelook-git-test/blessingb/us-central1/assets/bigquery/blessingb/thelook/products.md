---
type: Table Context
title: "blessingb.thelook.products"
description: "One row per product SKU with brand, category, department, retail price, and unit cost."
resource: "projects/blessingb/locations/us/entryGroups/@bigquery/entries/bigquery.googleapis.com/projects/blessingb/datasets/thelook/tables/products"
tags:
  - bigquery
  - table-context
extra:
  resource:
    parent: thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook
---
# `blessingb.thelook.products`

## Table Overview & Grain
- **Physical Table:** `blessingb.thelook.products`
- **Primary Key / Grain:** `id` - one row per product (SKU).

## Key Columns & Business Semantics

| Column | Type | Business Meaning & Rules |
| :--- | :--- | :--- |
| `id` | `INT64` | Product identifier. Primary key. |
| `name` | `STRING` | Product name. Not unique across IDs; two rows have null names. |
| `brand` | `STRING` | Product brand. |
| `category` | `STRING` | One of 26 categories, such as Jeans, Dresses, Outerwear & Coats, Tops & Tees. |
| `department` | `STRING` | `Men` or `Women`. |
| `sku` | `STRING` | Stock keeping unit, unique per product. |
| `retail_price` | `FLOAT64` | List price in USD. |
| `cost` | `FLOAT64` | Cost of goods in USD. Never above `retail_price`. |
| `distribution_center_id` | `INT64` | Warehouse that stocks the product. Joins to `distribution_centers.id`. |

## Join Relationships
- Joins to [`order_items`](/thelook-git-test/blessingb/us-central1/assets/bigquery/blessingb/thelook/order_items.md) on `products.id = order_items.product_id` (one-to-many).

## Querying Rules & Caveats
- Group or deduplicate products by `products.id` (or `sku`), because multiple product IDs can share a `name`.
- **Related Concepts:** [`Revenue`](/thelook-git-test/blessingb/us-central1/documents/revenue.md)
