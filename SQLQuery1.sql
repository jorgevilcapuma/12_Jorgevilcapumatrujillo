-- ============================================================
-- BASE DE DATOS: AgroConecta
-- SCRIPT DE ESTRUCTURA
-- ============================================================
USE master;
GO
IF DB_ID('AgroConecta') IS NOT NULL
    DROP DATABASE AgroConecta;
GO
CREATE DATABASE AgroConecta;
GO
USE AgroConecta;
GO

-- ------------------------------------------------------------
-- Tabla: Client
-- ------------------------------------------------------------
CREATE TABLE Client (
    id_client   INT IDENTITY(1,1) NOT NULL,
    first_name  VARCHAR(100) NOT NULL,
    last_name   VARCHAR(100) NOT NULL,
    dni         VARCHAR(8)   NOT NULL,
    email       VARCHAR(100) NOT NULL,
    phone       VARCHAR(15)  NOT NULL,
    CONSTRAINT cliente_pk PRIMARY KEY (id_client)
);
GO

-- ------------------------------------------------------------
-- Tabla: Address
-- ------------------------------------------------------------
CREATE TABLE Address (
    id_address  INT IDENTITY(1,1) NOT NULL,
    id_client   INT           NOT NULL,
    street      VARCHAR(100)  NOT NULL,
    number      VARCHAR(10)   NOT NULL,
    district    VARCHAR(50)   NOT NULL,
    reference   VARCHAR(255)  NULL,
    CONSTRAINT direccion_pk PRIMARY KEY (id_address)
);
GO

-- ------------------------------------------------------------
-- Tabla: Category
-- ------------------------------------------------------------
CREATE TABLE Category (
    id_category   INT IDENTITY(1,1) NOT NULL,
    category_name VARCHAR(50) NOT NULL,
    CONSTRAINT categoria_pk PRIMARY KEY (id_category)
);
GO

-- ------------------------------------------------------------
-- Tabla: Product
-- ------------------------------------------------------------
CREATE TABLE Product (
    id_product    INT IDENTITY(1,1) NOT NULL,
    product_name  VARCHAR(100) NOT NULL,
    description   VARCHAR(255) NULL,
    unit_measure  VARCHAR(20)  NOT NULL,
    id_category   INT          NOT NULL,
    CONSTRAINT producto_pk PRIMARY KEY (id_product)
);
GO

-- ------------------------------------------------------------
-- Tabla: Supplier
-- ------------------------------------------------------------
CREATE TABLE Supplier (
    id_supplier  INT IDENTITY(1,1) NOT NULL,
    farm_name    VARCHAR(100) NOT NULL,
    farmer_name  VARCHAR(100) NOT NULL,
    ruc          VARCHAR(11)  NOT NULL,
    phone        VARCHAR(15)  NOT NULL,
    region       VARCHAR(50)  NOT NULL,
    CONSTRAINT proveedor_pk PRIMARY KEY (id_supplier)
);
GO

-- ------------------------------------------------------------
-- Tabla: Supplier_Product (N:M)
-- ------------------------------------------------------------
CREATE TABLE Supplier_Product (
    id_supplier  INT           NOT NULL,
    id_product   INT           NOT NULL,
    price        DECIMAL(10,2) NOT NULL,
    CONSTRAINT proveedor_producto_pk PRIMARY KEY (id_supplier, id_product)
);
GO

-- ------------------------------------------------------------
-- Tabla: Order
-- ------------------------------------------------------------
CREATE TABLE [Order] (
    id_order    INT IDENTITY(1,1) NOT NULL,
    id_client   INT           NOT NULL,
    order_date  DATETIME      NOT NULL,
    status      VARCHAR(30)   NOT NULL,
    CONSTRAINT pedido_pk PRIMARY KEY (id_order)
);
GO

-- ------------------------------------------------------------
-- Tabla: Order_Detail
-- ------------------------------------------------------------
CREATE TABLE Order_Detail (
    id_detail    INT IDENTITY(1,1) NOT NULL,
    id_order     INT           NOT NULL,
    id_supplier  INT           NOT NULL,
    id_product   INT           NOT NULL,
    quantity     DECIMAL(10,2) NOT NULL,
    unit_price   DECIMAL(10,2) NOT NULL,
    CONSTRAINT detalle_pedido_pk PRIMARY KEY (id_detail)
);
GO

 Script de Restricciones 
Revisa completo el script te envìe las restricciones 


-- ============================================================
-- SCRIPT DE RESTRICCIONES
-- ============================================================

-- ---------- UNIQUE ----------
ALTER TABLE Client
    ADD CONSTRAINT uq_client_dni   UNIQUE (dni),
        CONSTRAINT uq_client_email UNIQUE (email);
GO
ALTER TABLE Supplier
    ADD CONSTRAINT uq_supplier_ruc UNIQUE (ruc);
GO
ALTER TABLE Category
    ADD CONSTRAINT uq_category_name UNIQUE (category_name);
GO

-- ---------- CHECK ----------
ALTER TABLE Client
    ADD CONSTRAINT ck_client_dni   CHECK (LEN(dni) = 8),
        CONSTRAINT ck_client_phone CHECK (LEN(phone) BETWEEN 9 AND 15);
GO
ALTER TABLE Supplier
    ADD CONSTRAINT ck_supplier_ruc CHECK (LEN(ruc) = 11);
GO
ALTER TABLE Supplier_Product
    ADD CONSTRAINT ck_sp_price CHECK (price > 0);
GO
ALTER TABLE Order_Detail
    ADD CONSTRAINT ck_od_quantity  CHECK (quantity > 0),
        CONSTRAINT ck_od_unitprice CHECK (unit_price > 0);
GO
ALTER TABLE [Order]
    ADD CONSTRAINT ck_order_status
    CHECK (status IN ('PENDIENTE','PAGADO','ENVIADO','ENTREGADO','CANCELADO'));
GO

-- ---------- DEFAULT ----------
ALTER TABLE [Order]
    ADD CONSTRAINT df_order_date   DEFAULT GETDATE()  FOR order_date,
        CONSTRAINT df_order_status DEFAULT 'PENDIENTE' FOR status;
GO

-- ---------- FOREIGN KEYS ----------
ALTER TABLE Address
    ADD CONSTRAINT fk_address_client
    FOREIGN KEY (id_client) REFERENCES Client(id_client);
GO

ALTER TABLE Product
    ADD CONSTRAINT fk_product_category
    FOREIGN KEY (id_category) REFERENCES Category(id_category);
GO

ALTER TABLE Supplier_Product
    ADD CONSTRAINT fk_sp_supplier
        FOREIGN KEY (id_supplier) REFERENCES Supplier(id_supplier),
    CONSTRAINT fk_sp_product
        FOREIGN KEY (id_product)  REFERENCES Product(id_product);
GO

ALTER TABLE [Order]
    ADD CONSTRAINT fk_order_client
    FOREIGN KEY (id_client) REFERENCES Client(id_client);
GO

ALTER TABLE Order_Detail
    ADD CONSTRAINT fk_od_order
        FOREIGN KEY (id_order) REFERENCES [Order](id_order),
    CONSTRAINT fk_od_supplier_product
        FOREIGN KEY (id_supplier, id_product)
        REFERENCES Supplier_Product(id_supplier, id_product);
GO


-- ============================================================
-- SCRIPT DE DATOS (INSERT - 10 registros por tabla)
-- ============================================================

-- ---------- Client ----------
INSERT INTO Client (first_name, last_name, dni, email, phone) VALUES
('Luis',     'Ramírez',   '45678901', 'luis.ramirez@mail.com',    '987654321'),
('María',    'Gonzales',  '45678902', 'maria.gonzales@mail.com',  '987654322'),
('Carlos',   'Pérez',     '45678903', 'carlos.perez@mail.com',    '987654323'),
('Ana',      'Torres',    '45678904', 'ana.torres@mail.com',      '987654324'),
('Jorge',    'Flores',    '45678905', 'jorge.flores@mail.com',    '987654325'),
('Lucía',    'Vargas',    '45678906', 'lucia.vargas@mail.com',    '987654326'),
('Pedro',    'Huamán',    '45678907', 'pedro.huaman@mail.com',    '987654327'),
('Sofía',    'Castillo',  '45678908', 'sofia.castillo@mail.com',  '987654328'),
('Diego',    'Rojas',     '45678909', 'diego.rojas@mail.com',     '987654329'),
('Valeria',  'Mendoza',   '45678910', 'valeria.mendoza@mail.com', '987654330');
GO

-- ---------- Address ----------
INSERT INTO Address (id_client, street, number, district, reference) VALUES
(1, 'Av. Los Álamos',   '123', 'Lima',      'Frente al parque'),
(2, 'Calle Las Flores', '456', 'Miraflores', 'Casa azul'),
(3, 'Jr. Progreso',     '789', 'Surco',      'Cerca al mercado'),
(4, 'Av. Perú',         '101', 'San Borja',  'Edificio rojo'),
(5, 'Calle Lima',       '202', 'La Molina',  'Al fondo'),
(6, 'Av. Arequipa',     '303', 'Lince',      'Puerta blanca'),
(7, 'Jr. Unión',        '404', 'Breña',      'Esquina'),
(8, 'Av. Brasil',       '505', 'Jesús María','Frente a la farmacia'),
(9, 'Calle Tacna',      '606', 'Magdalena',  'Sin referencia'),
(10,'Av. Grau',         '707', 'Barranco',   'Casa verde');
GO

-- ---------- Category ----------
INSERT INTO Category (category_name) VALUES
('Fruta'),('Verdura'),('Tubérculo'),('Cereal'),('Legumbre'),
('Hierba aromática'),('Hortaliza'),('Grano'),('Raíz'),('Fruto seco');
GO

-- ---------- Product ----------
INSERT INTO Product (product_name, description, unit_measure, id_category) VALUES
('Manzana Delicia',  'Manzana roja importada',     'KG',    1),
('Plátano Sedita',   'Plátano de seda',            'KG',    1),
('Lechuga Romana',   'Lechuga fresca',             'UNIDAD',2),
('Papa Huayro',      'Papa peruana',               'KG',    3),
('Camote Amarillo',  'Camote dulce',               'KG',    3),
('Arroz Extra',      'Arroz blanco extra',         'KG',    4),
('Frijol Canario',   'Frijol de alta calidad',     'KG',    5),
('Albahaca Fresca',  'Albahaca aromática',         'ATADO', 6),
('Tomate Italiano',  'Tomate fresco',              'KG',    7),
('Avena Grano',      'Avena natural',              'KG',    8);
GO

-- ---------- Supplier ----------
INSERT INTO Supplier (farm_name, farmer_name, ruc, phone, region) VALUES
('Fundo El Sol',       'José Pérez',    '20123456781', '988111111', 'Lima'),
('Agro Valle Verde',   'María López',   '20123456782', '988111112', 'Junín'),
('Hacienda San José',  'Carlos Ruiz',   '20123456783', '988111113', 'Arequipa'),
('Granja Andina',      'Ana Torres',    '20123456784', '988111114', 'Cusco'),
('Fundo La Esperanza', 'Pedro Silva',   '20123456785', '988111115', 'Piura'),
('Agrícola Norte',     'Lucía Ríos',    '20123456786', '988111116', 'Trujillo'),
('Fundo Los Pinos',    'Jorge Vargas',  '20123456787', '988111117', 'Ica'),
('Agro Sur',           'Sofía Castro',  '20123456788', '988111118', 'Tacna'),
('Fundo Central',      'Diego Rojas',   '20123456789', '988111119', 'Huancayo'),
('Hacienda Real',      'Valeria Cruz',  '20123456790', '988111120', 'Chiclayo');
GO

-- ---------- Supplier_Product ----------
INSERT INTO Supplier_Product (id_supplier, id_product, price) VALUES
(1, 1, 3.50),(2, 2, 2.80),(3, 3, 1.20),(4, 4, 1.90),(5, 5, 2.10),
(6, 6, 4.50),(7, 7, 5.20),(8, 8, 0.90),(9, 9, 2.60),(10,10, 3.00);
GO

-- ---------- Order ----------
INSERT INTO [Order] (id_client, order_date, status) VALUES
(1, '2026-01-05 10:15:00', 'PAGADO'),
(2, '2026-01-06 11:30:00', 'PENDIENTE'),
(3, '2026-01-07 09:00:00', 'ENVIADO'),
(4, '2026-01-08 14:20:00', 'ENTREGADO'),
(5, '2026-01-09 16:45:00', 'PAGADO'),
(6, '2026-01-10 08:30:00', 'CANCELADO'),
(7, '2026-01-11 12:00:00', 'PENDIENTE'),
(8, '2026-01-12 13:25:00', 'ENVIADO'),
(9, '2026-01-13 15:10:00', 'ENTREGADO'),
(10,'2026-01-14 17:50:00', 'PAGADO');
GO

-- ---------- Order_Detail ----------
INSERT INTO Order_Detail (id_order, id_supplier, id_product, quantity, unit_price) VALUES
(1, 1, 1, 2.00, 3.50),
(2, 2, 2, 1.50, 2.80),
(3, 3, 3, 5.00, 1.20),
(4, 4, 4, 3.00, 1.90),
(5, 5, 5, 4.00, 2.10),
(6, 6, 6, 2.00, 4.50),
(7, 7, 7, 1.00, 5.20),
(8, 8, 8, 6.00, 0.90),
(9, 9, 9, 2.50, 2.60),
(10,10,10,3.00, 3.00);
GO


-- ============================================================
-- SCRIPT CRUD
-- ============================================================

-- ============ CREATE (INSERT) ============
-- Insertar un nuevo cliente
INSERT INTO Client (first_name, last_name, dni, email, phone)
VALUES ('Nuevo', 'Cliente', '99999999', 'nuevo.cliente@mail.com', '999888777');

-- Insertar una nueva orden
INSERT INTO [Order] (id_client, status)
VALUES (1, 'PENDIENTE');
GO

-- ============ READ (SELECT) ============
-- Leer todos los clientes
SELECT * FROM Client;

-- Leer todas las órdenes con el nombre del cliente
SELECT o.id_order, c.first_name + ' ' + c.last_name AS cliente,
       o.order_date, o.status
FROM [Order] o
INNER JOIN Client c ON o.id_client = c.id_client;
GO

-- ============ UPDATE ============
-- Actualizar el estado de una orden
UPDATE [Order] SET status = 'PAGADO' WHERE id_order = 2;

-- Actualizar teléfono de un cliente
UPDATE Client SET phone = '999111222' WHERE id_client = 1;
GO

-- ============ DELETE ============
-- Eliminar un detalle (por PK)
DELETE FROM Order_Detail WHERE id_detail = 10;

-- Eliminar un cliente sin órdenes (ejemplo seguro)
DELETE FROM Client WHERE id_client = 11 AND NOT EXISTS (
    SELECT 1 FROM [Order] WHERE id_client = 11
);
GO

-- ============================================================
-- CONSULTAS MULTITABLA
-- ============================================================

-- 1. Cliente + dirección(es) registradas
SELECT c.id_client, c.first_name + ' ' + c.last_name AS cliente,
       a.street, a.number, a.district
FROM Client c
INNER JOIN Address a ON c.id_client = a.id_client;
GO

-- 2. Órdenes con datos del cliente y total de la compra
SELECT o.id_order, c.first_name + ' ' + c.last_name AS cliente,
       o.order_date, o.status,
       SUM(od.quantity * od.unit_price) AS total
FROM [Order] o
INNER JOIN Client c        ON o.id_client = c.id_client
INNER JOIN Order_Detail od ON o.id_order  = od.id_order
GROUP BY o.id_order, c.first_name, c.last_name, o.order_date, o.status
ORDER BY o.id_order;
GO

-- 3. Productos con su categoría
SELECT p.id_product, p.product_name, c.category_name, p.unit_measure
FROM Product p
INNER JOIN Category c ON p.id_category = c.id_category
ORDER BY c.category_name;
GO

-- 4. Proveedores y productos que ofrecen con precio
SELECT s.farm_name, s.farmer_name, p.product_name, sp.price
FROM Supplier s
INNER JOIN Supplier_Product sp ON s.id_supplier = sp.id_supplier
INNER JOIN Product p           ON sp.id_product = p.id_product
ORDER BY s.farm_name;
GO

-- 5. Detalle completo de una orden (cliente + producto + proveedor + precio)
SELECT o.id_order, c.first_name + ' ' + c.last_name AS cliente,
       p.product_name, s.farm_name AS proveedor,
       od.quantity, od.unit_price,
       (od.quantity * od.unit_price) AS subtotal
FROM [Order] o
INNER JOIN Client c           ON o.id_client  = c.id_client
INNER JOIN Order_Detail od    ON o.id_order   = od.id_order
INNER JOIN Product p          ON od.id_product  = p.id_product
INNER JOIN Supplier s         ON od.id_supplier = s.id_supplier
ORDER BY o.id_order, p.product_name;
GO

-- 6. Total comprado por cada cliente
SELECT c.id_client, c.first_name + ' ' + c.last_name AS cliente,
       COUNT(DISTINCT o.id_order) AS ordenes,
       SUM(od.quantity * od.unit_price) AS total_gastado
FROM Client c
INNER JOIN [Order] o       ON c.id_client = o.id_client
INNER JOIN Order_Detail od ON o.id_order  = od.id_order
GROUP BY c.id_client, c.first_name, c.last_name
ORDER BY total_gastado DESC;
GO

-- 7. Producto más vendido (por cantidad)
SELECT TOP 1 p.product_name, SUM(od.quantity) AS total_vendido
FROM Order_Detail od
INNER JOIN Product p ON od.id_product = p.id_product
GROUP BY p.product_name
ORDER BY total_vendido DESC;
GO

-- 8. Proveedor con mayor monto vendido
SELECT s.farm_name, SUM(od.quantity * od.unit_price) AS monto_total
FROM Supplier s
INNER JOIN Order_Detail od ON s.id_supplier = od.id_supplier
GROUP BY s.farm_name
ORDER BY monto_total DESC;
GO

-- 9. Órdenes por estado con su cantidad y monto
SELECT o.status, COUNT(DISTINCT o.id_order) AS num_ordenes,
       SUM(od.quantity * od.unit_price) AS monto_total
FROM [Order] o
INNER JOIN Order_Detail od ON o.id_order = od.id_order
GROUP BY o.status
ORDER BY monto_total DESC;
GO

-- 10. Clientes con al menos 1 orden PAGADA y su última orden
SELECT c.id_client, c.first_name + ' ' + c.last_name AS cliente,
       MAX(o.order_date) AS ultima_orden,
       COUNT(o.id_order) AS total_ordenes
FROM Client c
INNER JOIN [Order] o ON c.id_client = o.id_client
WHERE o.status = 'PAGADO'
GROUP BY c.id_client, c.first_name, c.last_name
ORDER BY ultima_orden DESC;
GO


SELECT * FROM Client;            -- MAESTRA: Clientes registrados.
SELECT * FROM Address;           -- MAESTRA: Direcciones de entrega por cliente.
SELECT * FROM Supplier;          -- MAESTRA: Proveedores / agricultores.
SELECT * FROM Category;          -- MAESTRA (catálogo): Categorías de productos.
SELECT * FROM Product;           -- MAESTRA: Catálogo de productos.
SELECT * FROM [Order];           -- TRANSACCIONAL (cabecera): Pedidos realizados.
SELECT * FROM Order_Detail;      -- TRANSACCIONAL (detalle): Líneas de cada pedido.
SELECT * FROM Supplier_Product;  -- ASOCIATIVA (N:M): Precio proveedor-producto.
GO
