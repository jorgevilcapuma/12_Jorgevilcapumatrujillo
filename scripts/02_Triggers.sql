-- ============================================================
-- SCRIPT DE TRIGGERS - BASE DE DATOS: AgroConecta
-- ============================================================
USE AgroConecta;
GO

IF OBJECT_ID('Audit_Order_Status', 'U') IS NULL
BEGIN
    CREATE TABLE Audit_Order_Status (
        id_audit      INT IDENTITY(1,1) NOT NULL,
        id_order      INT          NOT NULL,
        old_status    VARCHAR(30)  NULL,
        new_status    VARCHAR(30)  NOT NULL,
        changed_by    VARCHAR(100) NOT NULL DEFAULT SYSTEM_USER,
        change_date   DATETIME     NOT NULL DEFAULT GETDATE(),
        CONSTRAINT audit_order_pk PRIMARY KEY (id_audit)
    );
END
GO

CREATE OR ALTER TRIGGER trg_AuditOrderStatus
ON [Order]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(status)
    BEGIN
        INSERT INTO Audit_Order_Status (id_order, old_status, new_status)
        SELECT 
            i.id_order,
            d.status,
            i.status
        FROM INSERTED i
        INNER JOIN DELETED d ON i.id_order = d.id_order
        WHERE i.status <> d.status;
    END
END;
GO

CREATE OR ALTER TRIGGER trg_SyncOrderDetailPrice
ON Order_Detail
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE od
    SET od.unit_price = sp.price
    FROM Order_Detail od
    INNER JOIN INSERTED i          ON od.id_detail  = i.id_detail
    INNER JOIN Supplier_Product sp ON i.id_supplier = sp.id_supplier
                                  AND i.id_product  = sp.id_product;
END;
GO

CREATE OR ALTER TRIGGER trg_PreventDeleteDeliveredOrder
ON [Order]
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM DELETED WHERE status = 'ENTREGADO')
    BEGIN
        RAISERROR('Operación denegada: No se puede eliminar una orden ENTREGADA.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END

    DELETE od 
    FROM Order_Detail od 
    INNER JOIN DELETED d ON od.id_order = d.id_order;

    DELETE o  
    FROM [Order] o      
    INNER JOIN DELETED d ON o.id_order  = d.id_order;
END;
GO

UPDATE [Order] SET status = 'ENVIADO' WHERE id_order = 1;
SELECT * FROM Audit_Order_Status;
GO

INSERT INTO Order_Detail (id_order, id_supplier, id_product, quantity, unit_price)
VALUES (1, 1, 1, 3.00, 1.00);
SELECT * FROM Order_Detail WHERE id_order = 1;
GO