-- ================================================================ -- DDL PREPARATORIO: Sistema Ecommify — PostgreSQL 16 -- Basado en dataset Brazilian E-Commerce Olist -- ================================================================ -- Extensión para UUID 

-- ── Tabla: customers ────────────────────────────────────────── 
CREATE TABLE customers ( 
    customer_id          UUID PRIMARY KEY DEFAULT gen_random_uuid(), 
    customer_unique_id   UUID NOT NULL UNIQUE, 
    zip_code_prefix      INTEGER NOT NULL 
    REFERENCES geolocation(zip_code_prefix), 
    customer_city        VARCHAR(60), 
    customer_state       CHAR(2) NOT NULL 
);

-- ── Tabla: orders (particionada por año) ────────────────────── 
CREATE TABLE orders ( 
    order_id                      UUID NOT NULL, 
    customer_id                   UUID NOT NULL 
        REFERENCES customers(customer_id) 
        ON DELETE RESTRICT, 
    order_status                  VARCHAR(20) NOT NULL 
        CHECK (order_status IN ('delivered', 
        'shipped','canceled','approved', 
        'processing','unavailable','invoiced','created')), 
    order_purchase_timestamp      TIMESTAMPTZ NOT NULL DEFAULT NOW(), 
    order_approved_at             TIMESTAMPTZ, 
    order_delivered_carrier_date  TIMESTAMPTZ, 
    order_delivered_customer_date TIMESTAMPTZ, 
    order_estimated_delivery_date TIMESTAMPTZ, 
    PRIMARY KEY (order_id, order_purchase_timestamp) 
) PARTITION BY RANGE (order_purchase_timestamp); -- Particiones anuales 

CREATE TABLE orders_2016 PARTITION OF orders 
FOR VALUES FROM ('2016-01-01') TO ('2017-01-01'); 

CREATE TABLE orders_2017 PARTITION OF orders 
FOR VALUES FROM ('2017-01-01') TO ('2018-01-01'); 

CREATE TABLE orders_2018 PARTITION OF orders 
FOR VALUES FROM ('2018-01-01') TO ('2019-01-01'); 

CREATE TABLE orders_default PARTITION OF orders DEFAULT; 

-- ── Tabla: order_items ──────────────────────────────────────── 
CREATE TABLE order_items ( 
    order_id         UUID NOT NULL REFERENCES orders(order_id), 
    order_item_id    SMALLINT NOT NULL, 
    product_id       UUID NOT NULL, 
    seller_id        UUID NOT NULL REFERENCES sellers(seller_id), 
    price            NUMERIC(10,2) NOT NULL CHECK (price >= 0), 
    freight_value    NUMERIC(10,2) NOT NULL CHECK (freight_value >= 0), 
    PRIMARY KEY (order_id, order_item_id) 
);

-- ── Tabla: order_payments ───────────────────────────────────── 
CREATE TABLE order_payments ( 
    order_id               UUID NOT NULL REFERENCES orders(order_id), 
    payment_sequential     SMALLINT NOT NULL, 
    payment_type           VARCHAR(15) NOT NULL 
    CHECK (payment_type IN ('credit_card', 
    'debit_card','boleto','voucher','not_defined')), 
    payment_installments   SMALLINT NOT NULL CHECK (payment_installments >= 1), 
    payment_value          NUMERIC(10,2) NOT NULL CHECK (payment_value > 0), 
    PRIMARY KEY (order_id, payment_sequential) 
);

-- ── Índices ─────────────────────────────────────────────────── 
CREATE INDEX idx_orders_customer   ON orders (customer_id); 
CREATE INDEX idx_orders_status     ON orders (order_status) WHERE order_status != 'delivered'; 
CREATE INDEX idx_items_product     ON order_items (product_id); 
CREATE INDEX idx_items_seller      ON order_items (seller_id); 
CREATE INDEX idx_pay_type          ON order_payments (payment_type); 
CREATE INDEX idx_customer_state    ON customers (customer_state); 