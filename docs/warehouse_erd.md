# Warehouse ERD — Star Schema

## Grain
One row in `fact_order_items` represents **one product line item within one order** (i.e., one row per `order_items` record from the source).
One row in `fact_payments` represents **one payment attempt against an order** (an order can have multiple payment attempts, e.g. a failed attempt followed by a successful retry).

## Design decision
`dim_category` and `dim_address` are kept as separate dimension tables rather than being flattened into `dim_product` / `dim_customer`. This creates a lightly "snowflaked" star rather than a pure star, trading one extra join for cleaner separation of concerns (a category or address can be updated independently without touching the product/customer row).

## Diagram

```mermaid
erDiagram
    dim_customer ||--o{ fact_order_items : "places"
    dim_customer ||--o{ fact_payments : "pays"
    dim_customer ||--o{ dim_address : "has"
    dim_product ||--o{ fact_order_items : "sold in"
    dim_category ||--o{ dim_product : "categorizes"
    dim_date ||--o{ fact_order_items : "ordered on"
    dim_date ||--o{ fact_payments : "paid on"
    dim_address ||--o{ fact_order_items : "ships to"

    dim_customer {
        int customer_key PK
        bigint customer_id
        text first_name
        text last_name
        text email
        text phone
        date signup_date
        boolean is_active
    }

    dim_category {
        int category_key PK
        int category_id
        text category_name
        text description
    }

    dim_product {
        int product_key PK
        bigint product_id
        text sku
        text product_name
        int category_key FK
        numeric unit_price
        numeric cost_price
        boolean is_active
    }

    dim_address {
        int address_key PK
        bigint address_id
        int customer_key FK
        text address_type
        text address_line
        text city
        text state
        text country
        text postal_code
        boolean is_default
    }

    dim_date {
        int date_key PK
        date full_date
        int year
        int month
        text month_name
        int day
        text day_of_week
        int quarter
        boolean is_weekend
    }

    fact_order_items {
        int order_item_key PK
        bigint order_id
        int product_key FK
        int customer_key FK
        int order_date_key FK
        int shipping_address_key FK
        int quantity
        numeric unit_price
        numeric discount_pct
        numeric line_amount
        text order_status
    }

    fact_payments {
        int payment_key PK
        bigint payment_id
        bigint order_id
        int customer_key FK
        int payment_date_key FK
        text payment_method
        text payment_status
        numeric amount
        text transaction_ref
    }
```
