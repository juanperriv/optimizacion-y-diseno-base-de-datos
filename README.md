# Arquitectura de Alta Disponibilidad Híbrida Complementaria para el Dataset Olist: PostgreSQL (CP) para Datos Transaccionales y MongoDB (AP) para Datos Flexibles — Trade-offs del Teorema CAP

----------------------------

## Descripción de entidades y relaciones del modelo ERM

![ERM](./docs/erm.png)

### Entidades

#### 1. `customers`
Representa a los clientes que realizan compras en la plataforma.

##### Atributos principales
- `customer_id`: identificador único del cliente (clave primaria).
- `customer_unique_id`: identificador alternativo único.
- `zip_code_prefix`: prefijo postal asociado al cliente.

##### Propósito en el negocio
Permite almacenar la información básica necesaria para asociar pedidos y ubicación geográfica de los compradores.

---

#### 2. `sellers`
Representa a los vendedores o comercios que ofrecen productos.

##### Atributos principales
- `seller_id`: identificador único del vendedor.
- `seller_unique_id`: identificador alternativo único.
- `zip_code_prefix`: prefijo postal del vendedor.

##### Propósito en el negocio
Gestiona la identificación y localización de los vendedores que participan en las órdenes.

---

#### 3. `orders`
Representa las órdenes de compra realizadas por los clientes.

##### Atributos principales
- `order_id`: identificador único de la orden.
- `customer_id`: referencia al cliente que realizó la compra.
- `order_status`: estado de la orden.
- `order_purchase_timestamp`: fecha de compra.
- `order_approved_at`: fecha de aprobación.
- `order_delivered_carrier_date`: fecha de entrega al transportista.
- `order_delivered_customer_date`: fecha de entrega al cliente.
- `order_estimated_delivery_date`: fecha estimada de entrega.

##### Propósito en el negocio
Centraliza el flujo transaccional del sistema de ventas.

---

#### 4. `order_items`
Representa los productos individuales incluidos dentro de una orden.

##### Atributos principales
- `order_id`: orden asociada.
- `order_item_id`: número secuencial del ítem dentro de la orden.
- `product_id`: producto vendido.
- `seller_id`: vendedor responsable.
- `shipping_limit_date`: fecha límite de envío.
- `price`: precio del producto.
- `freight_value`: costo de envío.

##### Propósito en el negocio
Permite manejar órdenes con múltiples productos y múltiples vendedores.

---

#### 5. `orders_payments`
Representa los pagos realizados para una orden.

##### Atributos principales
- `order_id`: orden pagada.
- `payment_sequential`: secuencia del pago.
- `payment_type`: tipo de pago.
- `payment_installments`: número de cuotas.
- `payment_value`: valor pagado.

##### Propósito en el negocio
Permite registrar pagos parciales, múltiples métodos de pago y pagos en cuotas.

---

#### 6. `products`
Representa el catálogo de productos disponibles.

##### Atributos principales
- `product_id`: identificador único del producto.
- `product_category_name`: categoría del producto.
- `product_name_length`: longitud del nombre.
- `product_description_length`: longitud de la descripción.
- `product_photos_qty`: cantidad de fotos.
- `product_weight_g`: peso en gramos.
- `product_length_cm`: largo del producto.
- `product_height_cm`: alto del producto.
- `product_width_cm`: ancho del producto.

##### Propósito en el negocio
Gestiona las características comerciales y logísticas de los productos.

---

#### 7. `reviews`
Representa las evaluaciones realizadas por los clientes sobre sus órdenes.

##### Atributos principales
- `review_id`: identificador de la reseña.
- `order_id`: orden evaluada.
- `review_score`: puntuación otorgada.
- `review_comment_title`: título del comentario.
- `review_comment_message`: contenido del comentario.
- `review_creation_date`: fecha de creación.
- `review_answer_timestamp`: fecha de respuesta.

##### Propósito en el negocio
Permite medir satisfacción y calidad del servicio.

---

#### 8. `geolocations`
Representa información geográfica asociada a códigos postales.

##### Atributos principales
- `zip_code_prefix`: prefijo postal.
- `latitude`: latitud.
- `longitude`: longitud.
- `city`: ciudad.
- `state`: estado o región.

##### Propósito en el negocio
Permite análisis geográficos y logísticos de clientes y vendedores.

---

### Descripción de relaciones

#### 1. `customers` → `orders`

##### Tipo
1:N

##### Clave foránea
`orders.customer_id`

##### Interpretación
Un cliente puede realizar múltiples compras, pero cada orden pertenece únicamente a un cliente.

---

#### 2. `orders` → `order_items`

##### Tipo
1:N

##### Clave foránea
`order_items.order_id`

##### Interpretación
Una orden puede incluir varios ítems distintos.

---

#### 3. `products` → `order_items`

##### Tipo
1:N

##### Clave foránea
`order_items.product_id`

##### Interpretación
El mismo producto puede venderse muchas veces.

---

#### 4. `sellers` → `order_items`

##### Tipo
1:N

##### Clave foránea
`order_items.seller_id`

##### Interpretación
Cada ítem vendido está asociado a un vendedor específico.

---

#### 5. `orders` → `orders_payments`

##### Tipo
1:N

##### Clave foránea
`orders_payments.order_id`

##### Interpretación
Una compra puede pagarse usando varios métodos o pagos parciales.

---

#### 6. `orders` → `reviews`

##### Tipo
1:N

##### Clave foránea
`reviews.order_id`

##### Interpretación
Los clientes pueden evaluar sus compras después de recibirlas.

---

#### 7. `geolocations` → `customers`

##### Tipo
1:N

##### Clave foránea
`customers.zip_code_prefix`

##### Interpretación
Varios clientes pueden compartir el mismo prefijo postal.

---

#### 8. `geolocations` → `sellers`

##### Tipo
1:N

##### Clave foránea
`sellers.zip_code_prefix`

##### Interpretación
Distintos vendedores pueden operar desde la misma zona geográfica.

---

### Restricciones de negocio identificadas

#### Restricciones de integridad

1. Todo cliente debe poseer un `customer_id` único.
2. Todo vendedor debe poseer un `seller_id` único.
3. Todo producto debe tener un `product_id` único.
4. Toda orden debe estar asociada obligatoriamente a un cliente existente.
5. Todo ítem de orden debe pertenecer a una orden válida.
6. Todo ítem de orden debe referenciar un producto existente.
7. Los pagos solo pueden registrarse sobre órdenes existentes.
8. Las reseñas solo pueden asociarse a órdenes existentes.

---

#### Restricciones operativas

1. Una orden puede contener múltiples productos.
2. Un mismo producto puede ser vendido múltiples veces.
3. Una orden puede involucrar varios vendedores.
4. Una orden puede pagarse en varias cuotas o mediante múltiples pagos.
5. El estado de una orden debe representar una etapa válida del proceso logístico.

---

#### Restricciones logísticas

1. Clientes y vendedores deben estar asociados a una ubicación geográfica válida.
2. El costo de envío (`freight_value`) no puede ser negativo.
3. Las dimensiones y peso del producto deben ser valores positivos.

---

#### Restricciones temporales

1. La fecha de aprobación de la orden debe ser posterior a la fecha de compra.
2. La fecha de entrega al cliente debe ser posterior a la fecha de despacho.
3. La fecha estimada de entrega debería ser posterior a la fecha de compra.

---

#### Restricciones de calidad y evaluación

1. La puntuación de reseña (`review_score`) debe estar dentro de un rango permitido (por ejemplo 1–5).
2. Solo órdenes completadas o entregadas deberían poder recibir reseñas.


## Modelo RDS

![Esquema](./postgresql/schema/schema.png)

## Modelo MongoDB

![Esquema](./mongodb/schema/schema.png)