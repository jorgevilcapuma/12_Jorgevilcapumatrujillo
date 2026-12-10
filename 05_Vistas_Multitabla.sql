-- ============================================================
-- SCRIPT DE VISTAS CON CONSULTAS MULTITABLA - AgroConecta
-- ============================================================
USE AgroConecta;
GO

CREATE OR ALTER VIEW vw_ClientesDirecciones AS
SELECT c.id_client, c.dni, c.first_name + ' ' + c.last_name AS cliente,
       a.district AS distrito, a.street + ' ' + a.number AS direccion, a.reference
FROM Client c
INNER JOIN Address a ON c.id_client = a.id_client;
GO

CREATE OR ALTER VIEW vw_CatalogoOfertaProveedores AS
SELECT p.id_product, p.product_name AS producto, cat.category_name AS categoria,
       p.unit_measure, s.farm_name AS proveedor, s.region, sp.price AS precio_oferta
FROM Product p
INNER JOIN Category cat        ON p.id_category = cat.id_category
INNER JOIN Supplier_Product sp ON p.id_product  = sp.id_product
INNER JOIN Supplier s          ON sp.id_supplier = s.id_supplier;
GO

CREATE OR ALTER VIEW vw_ResumenOrdenes AS
SELECT o.id_order, c.first_name + ' ' + c.last_name AS cliente,
       o.order_date, o.status,
       SUM(od.quantity * od.unit_price) AS total_orden
FROM [Order] o
INNER JOIN Client c        ON o.id_client = c.id_client
INNER JOIN Order_Detail od ON o.id_order  = od.id_order
GROUP BY o.id_order, c.first_name, c.last_name, o.order_date, o.status;
GO

CREATE OR ALTER VIEW vw_DetalleCompletoOrdenes AS
SELECT o.id_order, c.first_name + ' ' + c.last_name AS cliente,
       p.product_name AS producto, s.farm_name AS proveedor,
       od.quantity, od.unit_price,
       (od.quantity * od.unit_price) AS subtotal
FROM [Order] o
INNER JOIN Client c        ON o.id_client   = c.id_client
INNER JOIN Order_Detail od ON o.id_order    = od.id_order
INNER JOIN Product p       ON od.id_product  = p.id_product
INNER JOIN Supplier s      ON od.id_supplier = s.id_supplier;
GO

CREATE OR ALTER VIEW vw_VentasPorProveedor AS
SELECT s.id_supplier, s.farm_name AS proveedor, s.region,
       COUNT(DISTINCT od.id_order) AS total_pedidos,
       SUM(od.quantity * od.unit_price) AS monto_total_vendido
FROM Supplier s
INNER JOIN Order_Detail od ON s.id_supplier = od.id_supplier
GROUP BY s.id_supplier, s.farm_name, s.region;
GO

SELECT * FROM vw_ClientesDirecciones;
SELECT * FROM vw_CatalogoOfertaProveedores;
SELECT * FROM vw_ResumenOrdenes;
SELECT * FROM vw_DetalleCompletoOrdenes;
SELECT * FROM vw_VentasPorProveedor;
GO