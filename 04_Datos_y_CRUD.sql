-- ============================================================
-- SCRIPT DE RESTRICCIONES - BASE DE DATOS: AgroConecta
-- ============================================================
USE AgroConecta;
GO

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

ALTER TABLE [Order]
    ADD CONSTRAINT df_order_date   DEFAULT GETDATE()   FOR order_date,
        CONSTRAINT df_order_status DEFAULT 'PENDIENTE' FOR status;
GO
ALTER TABLE Audit_Order_Status
    ADD CONSTRAINT df_audit_user DEFAULT SYSTEM_USER FOR changed_by,
        CONSTRAINT df_audit_date DEFAULT GETDATE()   FOR change_date;
GO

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