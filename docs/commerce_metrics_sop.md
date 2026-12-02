# theLook E-Commerce Metrics SOP

## Scope

Authoritative business logic for the five tables in `blessingb.thelook`:
`orders`, `order_items`, `products`, `users`, and `distribution_centers`.
All monetary amounts are in US dollars and all timestamps are UTC.

## Join Keys

| From | To | Cardinality |
| :--- | :--- | :--- |
| `order_items.order_id` | `orders.order_id` | Many items to one order |
| `order_items.product_id` | `products.id` | Many items to one product |
| `order_items.user_id` | `users.id` | Many items to one customer |
| `orders.user_id` | `users.id` | Many orders to one customer |
| `products.distribution_center_id` | `distribution_centers.id` | Many products to one warehouse |

Every order has a customer and every order item has a product, so inner joins lose no rows. Never join `order_items.inventory_item_id` to `products.id`.

## Order Status Rules

Valid title-case values are `Processing`, `Shipped`, `Complete`, `Cancelled`, and `Returned`.

- Normal lifecycle: `Processing` -> `Shipped` -> `Complete`.
- `Cancelled` orders never shipped (`shipped_at` is null).
- `Returned` orders were delivered and sent back (`returned_at` holds the return timestamp).
- An order and all of its `order_items` rows carry the same status.

## Metric Definitions

- **Revenue:** `SUM(order_items.sale_price)` for items with `status = 'Complete'`. Excludes `Cancelled`, `Returned`, `Processing`, and `Shipped`. Dated by `order_items.created_at`. No tax or shipping charges exist in the dataset.
- **Completed orders:** `COUNT(DISTINCT order_id)` where `status = 'Complete'`.
- **Average order value (AOV):** `Revenue / Completed orders` over the same period.
- **Units sold:** `COUNT(*)` of `order_items` rows where `status = 'Complete'` (one row per unit; there is no quantity column).
- **Return rate:** `COUNTIF(status = 'Returned') / COUNTIF(status IN ('Complete', 'Returned'))`.
- **Gross margin:** `SUM(order_items.sale_price - products.cost)` where `status = 'Complete'`.
- **Customers / Buyers:** Customers are distinct `users.id`. A buyer is a customer with at least one `Complete` order.

## Known Source Data Quirks

- `order_items.created_at` differs from `orders.created_at` by up to four days while `shipped_at` and `delivered_at` match across both tables.
- `users.country` contains `Brasil` (zero rows for `Brazil`) and both `España` and `Spain`.
- `users.email` contains duplicate values; count customers by `users.id`.
