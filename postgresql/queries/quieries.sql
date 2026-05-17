-- =========================================================
-- CONSULTAS SQL
-- PostgreSQL 16 · Dataset E-Commerce
-- =========================================================


-- =========================================================
-- 1. TOTAL DE CLIENTES POR ESTADO
-- =========================================================
SELECT
    customer_state,
    COUNT(*) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;


-- =========================================================
-- 2. CLIENTES POR ZIP CODE
-- =========================================================
SELECT
    zip_code_prefix,
    COUNT(*) AS total_customers
FROM customers
GROUP BY zip_code_prefix
ORDER BY total_customers DESC
LIMIT 20;


-- =========================================================
-- 3. PRODUCTOS MÁS VENDIDOS
-- =========================================================
SELECT
    product_id,
    COUNT(*) AS total_items_sold
FROM order_items
GROUP BY product_id
ORDER BY total_items_sold DESC
LIMIT 20;


-- =========================================================
-- 4. SELLERS CON MAYORES INGRESOS
-- =========================================================
SELECT
    seller_id,
    ROUND(SUM(price), 2) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- =========================================================
-- 5. SELLERS CON MÁS PRODUCTOS VENDIDOS
-- =========================================================
SELECT
    seller_id,
    COUNT(*) AS total_products_sold
FROM order_items
GROUP BY seller_id
ORDER BY total_products_sold DESC
LIMIT 10;


-- =========================================================
-- 6. PRECIO PROMEDIO DE PRODUCTOS
-- =========================================================
SELECT
    ROUND(AVG(price), 2) AS avg_product_price
FROM order_items;


-- =========================================================
-- 7. COSTO PROMEDIO DE FREIGHT
-- =========================================================
SELECT
    ROUND(AVG(freight_value), 2) AS avg_freight
FROM order_items;


-- =========================================================
-- 8. COMPARACIÓN ENTRE PRECIO Y FREIGHT
-- =========================================================
SELECT
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(freight_value), 2) AS avg_freight
FROM order_items;


-- =========================================================
-- 9. PRODUCTOS CON FREIGHT MÁS COSTOSO
-- =========================================================
SELECT
    product_id,
    MAX(freight_value) AS max_freight
FROM order_items
GROUP BY product_id
ORDER BY max_freight DESC
LIMIT 20;


-- =========================================================
-- 10. SELLERS CON FREIGHT PROMEDIO MÁS ALTO
-- =========================================================
SELECT
    seller_id,
    ROUND(AVG(freight_value), 2) AS avg_freight
FROM order_items
GROUP BY seller_id
ORDER BY avg_freight DESC
LIMIT 10;


-- =========================================================
-- 11. MÉTODOS DE PAGO MÁS UTILIZADOS
-- =========================================================
SELECT
    payment_type,
    COUNT(*) AS total_payments
FROM order_payments
GROUP BY payment_type
ORDER BY total_payments DESC;


-- =========================================================
-- 12. VALOR TOTAL POR MÉTODO DE PAGO
-- =========================================================
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- =========================================================
-- 13. PROMEDIO DE CUOTAS POR MÉTODO DE PAGO
-- =========================================================
SELECT
    payment_type,
    ROUND(AVG(payment_installments), 2) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY avg_installments DESC;


-- =========================================================
-- 14. VALOR PROMEDIO DE PAGO
-- =========================================================
SELECT
    ROUND(AVG(payment_value), 2) AS avg_payment_value
FROM order_payments;


-- =========================================================
-- 15. PAGOS MÁS ALTOS REGISTRADOS
-- =========================================================
SELECT
    order_id,
    payment_type,
    payment_value
FROM order_payments
ORDER BY payment_value DESC
LIMIT 20;


-- =========================================================
-- 16. PAGOS EN MÁS CUOTAS
-- =========================================================
SELECT
    order_id,
    payment_type,
    payment_installments,
    payment_value
FROM order_payments
ORDER BY payment_installments DESC
LIMIT 20;


-- =========================================================
-- 17. DISTRIBUCIÓN DE CUOTAS
-- =========================================================
SELECT
    payment_installments,
    COUNT(*) AS total_transactions
FROM order_payments
GROUP BY payment_installments
ORDER BY payment_installments;


-- =========================================================
-- 18. TOTAL RECAUDADO EN LA PLATAFORMA
-- =========================================================
SELECT
    ROUND(SUM(payment_value), 2) AS total_platform_revenue
FROM order_payments;


-- =========================================================
-- 19. CANTIDAD DE ITEMS POR SELLER
-- =========================================================
SELECT
    seller_id,
    COUNT(*) AS total_items
FROM order_items
GROUP BY seller_id
ORDER BY total_items DESC
LIMIT 20;


-- =========================================================
-- 20. PRODUCTOS CON MAYOR PRECIO PROMEDIO
-- =========================================================
SELECT
    product_id,
    ROUND(AVG(price), 2) AS avg_price
FROM order_items
GROUP BY product_id
ORDER BY avg_price DESC
LIMIT 20;


-- =========================================================
-- 21. PRODUCTOS MÁS BARATOS
-- =========================================================
SELECT
    product_id,
    MIN(price) AS min_price
FROM order_items
GROUP BY product_id
ORDER BY min_price ASC
LIMIT 20;


-- =========================================================
-- 22. SELLERS CON MAYOR PRECIO PROMEDIO
-- =========================================================
SELECT
    seller_id,
    ROUND(AVG(price), 2) AS avg_price
FROM order_items
GROUP BY seller_id
ORDER BY avg_price DESC
LIMIT 20;


-- =========================================================
-- 23. VALIDACIÓN DE PAGOS INVÁLIDOS
-- =========================================================
SELECT *
FROM order_payments
WHERE payment_value <= 0;


-- =========================================================
-- 24. VALIDACIÓN DE FREIGHT NEGATIVO
-- =========================================================
SELECT *
FROM order_items
WHERE freight_value < 0;


-- =========================================================
-- 25. VALIDACIÓN DE PRECIOS NEGATIVOS
-- =========================================================
SELECT *
FROM order_items
WHERE price < 0;