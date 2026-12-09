-- ============================================================
-- Warehouse DDL: staging + analytics (star schema)
-- ============================================================

-- -------------------- SCHEMAS --------------------
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- -------------------- STAGING TABLES --------------------
-- Raw copies of the 7 source tables, loaded by Airbyte.
-- Column types mirror the source (shop schema).

CREATE TABLE IF NOT EXISTS staging.categories (
    category_id    integer PRIMARY KEY,
    category_name  text NOT NULL,
    description    text,
    created_at     timestamptz NOT NULL,
    updated_at     timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.customers (
    customer_id    bigint PRIMARY KEY,
    first_name     text NOT NULL,
    last_name      text NOT NULL,
    email          text,
    phone          text,
    signup_date    date NOT NULL,
    is_active      boolean NOT NULL,
    created_at     timestamptz NOT NULL,
    updated_at     timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.addresses (
    address_id     bigint PRIMARY KEY,
    customer_id    bigint NOT NULL,
    address_type   text NOT NULL,
    address_line   text NOT NULL,
    city           text NOT NULL,
    state          text NOT NULL,
    country        text NOT NULL,
    postal_code    text,
    is_default     boolean NOT NULL,
    created_at     timestamptz NOT NULL,
    updated_at     timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.products (
    product_id     bigint PRIMARY KEY,
    category_id    integer NOT NULL,
    sku            text NOT NULL,
    product_name   text NOT NULL,
    unit_price     numeric NOT NULL,
    cost_price     numeric,
    is_active      boolean NOT NULL,
    created_at     timestamptz NOT NULL,
    updated_at     timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.orders (
    order_id             bigint PRIMARY KEY,
    customer_id          bigint NOT NULL,
    shipping_address_id  bigint,
    order_date           timestamptz NOT NULL,
    status               text NOT NULL,
    total_amount         numeric NOT NULL,
    created_at           timestamptz NOT NULL,
    updated_at           timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.order_items (
    order_item_id  bigint PRIMARY KEY,
    order_id       bigint NOT NULL,
    product_id     bigint NOT NULL,
    quantity       integer NOT NULL,
    unit_price     numeric NOT NULL,
    discount_pct   numeric NOT NULL,
    created_at     timestamptz NOT NULL,
    updated_at     timestamptz NOT NULL
);

CREATE TABLE IF NOT EXISTS staging.payments (
    payment_id       bigint PRIMARY KEY,
    order_id         bigint NOT NULL,
    payment_method   text NOT NULL,
    payment_status   text NOT NULL,
    amount           numeric NOT NULL,
    transaction_ref  text,
    paid_at          timestamptz,
    created_at       timestamptz NOT NULL,
    updated_at       timestamptz NOT NULL
);

-- -------------------- ANALYTICS: DIMENSIONS --------------------

CREATE TABLE IF NOT EXISTS analytics.dim_category (
    category_key   serial PRIMARY KEY,
    category_id    integer NOT NULL UNIQUE,
    category_name  text NOT NULL,
    description    text
);

CREATE TABLE IF NOT EXISTS analytics.dim_product (
    product_key    serial PRIMARY KEY,
    product_id     bigint NOT NULL UNIQUE,
    sku            text NOT NULL,
    product_name   text NOT NULL,
    category_key   integer REFERENCES analytics.dim_category(category_key),
    unit_price     numeric NOT NULL,
    cost_price     numeric,
    is_active      boolean NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_customer (
    customer_key   serial PRIMARY KEY,
    customer_id    bigint NOT NULL UNIQUE,
    first_name     text NOT NULL,
    last_name      text NOT NULL,
    email          text,
    phone          text,
    signup_date    date NOT NULL,
    is_active      boolean NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_address (
    address_key    serial PRIMARY KEY,
    address_id     bigint NOT NULL UNIQUE,
    customer_key   integer REFERENCES analytics.dim_customer(customer_key),
    address_type   text NOT NULL,
    address_line   text NOT NULL,
    city           text NOT NULL,
    state          text NOT NULL,
    country        text NOT NULL,
    postal_code    text,
    is_default     boolean NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_key       integer PRIMARY KEY,   -- e.g. 20260127
    full_date      date NOT NULL UNIQUE,
    year           integer NOT NULL,
    month          integer NOT NULL,
    month_name     text NOT NULL,
    day            integer NOT NULL,
    day_of_week    text NOT NULL,
    quarter        integer NOT NULL,
    is_weekend     boolean NOT NULL
);

-- -------------------- ANALYTICS: FACTS --------------------

CREATE TABLE IF NOT EXISTS analytics.fact_order_items (
    order_item_key       serial PRIMARY KEY,
    order_id             bigint NOT NULL,
    product_key          integer REFERENCES analytics.dim_product(product_key),
    customer_key         integer REFERENCES analytics.dim_customer(customer_key),
    order_date_key       integer REFERENCES analytics.dim_date(date_key),
    shipping_address_key integer REFERENCES analytics.dim_address(address_key),
    quantity             integer NOT NULL,
    unit_price           numeric NOT NULL,
    discount_pct         numeric NOT NULL,
    line_amount          numeric NOT NULL,
    order_status         text NOT NULL
);

CREATE TABLE IF NOT EXISTS analytics.fact_payments (
    payment_key      serial PRIMARY KEY,
    payment_id       bigint NOT NULL UNIQUE,
    order_id         bigint NOT NULL,
    customer_key     integer REFERENCES analytics.dim_customer(customer_key),
    payment_date_key integer REFERENCES analytics.dim_date(date_key),
    payment_method   text NOT NULL,
    payment_status   text NOT NULL,
    amount           numeric NOT NULL,
    transaction_ref  text
);
