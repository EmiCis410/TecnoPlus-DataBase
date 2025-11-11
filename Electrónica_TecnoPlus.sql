-- ============================================================
-- Base de datos: ElectronicaTecnoPlus
-- Autor: Emiliano Lara Cisneros
-- Fecha: 13-Oct-2025
-- Descripción: Código de la base de datos para la gestión 
--              de la tienda electrónica TecnoPlus
-- ============================================================

CREATE DATABASE ElectronicaTecnoPlus;
GO

USE ElectronicaTecnoPlus;
GO

-- ============================================================
-- TABLA: Usuario
-- ============================================================
CREATE TABLE Usuario (
    ID_Usuario INT IDENTITY(1,1) PRIMARY KEY,
    Nombre_Usuario NVARCHAR(50) NOT NULL UNIQUE,
    Contrasena NVARCHAR(100) NOT NULL,
    Nombre_Completo NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100),
    Rol NVARCHAR(30) CHECK (Rol IN ('Vendedor', 'Administrador'))
);
GO

-- ============================================================
-- TABLA: Cliente
-- ============================================================
CREATE TABLE Cliente (
    ID_Cliente INT IDENTITY(1,1) PRIMARY KEY,
    Nombre_Usuario NVARCHAR(50) NOT NULL UNIQUE,
    Contrasena NVARCHAR(100) NOT NULL,
    Nombre_Completo NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100),
    Direccion NVARCHAR(150)
);
GO

-- ============================================================
-- TABLA: Producto
-- ============================================================
CREATE TABLE Producto (
    ID_Producto INT IDENTITY(1,1) PRIMARY KEY,
    Nombre NVARCHAR(100) NOT NULL,
    Descripcion NVARCHAR(255),
    Precio DECIMAL(10,2) NOT NULL CHECK (Precio >= 0),
    Stock INT NOT NULL CHECK (Stock >= 0),
    Stock_Minimo INT DEFAULT 0 CHECK (Stock_Minimo >= 0)
);
GO

-- ============================================================
-- TABLA: Compra
-- ============================================================
CREATE TABLE Compra (
    ID_Compra INT IDENTITY(1,1) PRIMARY KEY,
    ID_Cliente INT NOT NULL,
    ID_Usuario INT NOT NULL,
    Fecha DATETIME DEFAULT GETDATE(),
    Descuento DECIMAL(10,2) DEFAULT 0,
    Total DECIMAL(10,2) NOT NULL CHECK (Total >= 0),
    Comprobante NVARCHAR(200),
    FOREIGN KEY (ID_Cliente) REFERENCES Cliente(ID_Cliente),
    FOREIGN KEY (ID_Usuario) REFERENCES Usuario(ID_Usuario)
);
GO

-- ============================================================
-- TABLA: Detalle_Compra
-- ============================================================
CREATE TABLE Detalle_Compra (
    ID_Detalle INT IDENTITY(1,1) PRIMARY KEY,
    ID_Compra INT NOT NULL,
    ID_Producto INT NOT NULL,
    Cantidad INT NOT NULL CHECK (Cantidad > 0),
    Precio_Unitario DECIMAL(10,2) NOT NULL CHECK (Precio_Unitario >= 0),
    Subtotal AS (Cantidad * Precio_Unitario) PERSISTED,
    FOREIGN KEY (ID_Compra) REFERENCES Compra(ID_Compra),
    FOREIGN KEY (ID_Producto) REFERENCES Producto(ID_Producto)
);
GO

-- ============================================================
-- VISTA: ReporteVentas (opcional)
-- ============================================================
CREATE VIEW vw_ReporteVentas AS
SELECT 
    C.ID_Compra,
    CL.Nombre_Completo AS Cliente,
    U.Nombre_Completo AS Vendedor,
    C.Fecha,
    SUM(DC.Cantidad * DC.Precio_Unitario) AS Subtotal,
    C.Descuento,
    C.Total
FROM Compra C
INNER JOIN Cliente CL ON C.ID_Cliente = CL.ID_Cliente
INNER JOIN Usuario U ON C.ID_Usuario = U.ID_Usuario
INNER JOIN Detalle_Compra DC ON C.ID_Compra = DC.ID_Compra
GROUP BY C.ID_Compra, CL.Nombre_Completo, U.Nombre_Completo, C.Fecha, C.Descuento, C.Total;
GO

/* ===========================================
   POBLADO DE TABLAS CON DATOS DE EJEMPLO
   =========================================== */

-- ===========================================
-- TABLA: Usuario
-- ===========================================
INSERT INTO Usuario (Nombre_Usuario, Contrasena, Nombre_Completo, Email, Rol)
VALUES 
('admin1', 'Admin123$', 'Teresa Ramírez', 'emiliano@tecnoplus.com', 'Administrador'),
('ventas1', 'Vendedor1$', 'Fernando Montoya', 'fernando@tecnoplus.com', 'Vendedor'),
('ventas2', 'Vendedor2$', 'María López', 'maria@tecnoplus.com', 'Vendedor'),
('ventas3', 'Vendedor3$', 'Luis Rodríguez', 'luis@tecnoplus.com', 'Vendedor'),
('ventas4', 'Vendedor4$', 'Sofía Martínez', 'sofia@tecnoplus.com', 'Vendedor');
GO

-- ===========================================
-- TABLA: Cliente
-- ===========================================
INSERT INTO Cliente (Nombre_Usuario, Contrasena, Nombre_Completo, Email, Direccion)
VALUES
('cliente1', '1234', 'Carlos Méndez', 'carlos@gmail.com', 'Av. Central 45'),
('cliente2', '1234', 'Ana Pérez', 'ana@gmail.com', 'Calle Hidalgo 12'),
('cliente3', '1234', 'Juan Torres', 'juan@gmail.com', 'Reforma 101'),
('cliente4', '1234', 'Lucía Ortega', 'lucia@gmail.com', 'Av. México 78'),
('cliente5', '1234', 'Pedro García', 'pedro@gmail.com', 'Juárez 230'),
('cliente6', '1234', 'Daniel Romero', 'daniel@gmail.com', 'Insurgentes 13'),
('cliente7', '1234', 'Paola Díaz', 'paola@gmail.com', 'Allende 56'),
('cliente8', '1234', 'Miguel Sánchez', 'miguel@gmail.com', 'Av. Universidad 87'),
('cliente9', '1234', 'Andrea López', 'andrea@gmail.com', 'Niños Héroes 200'),
('cliente10', '1234', 'Jesús Fernández', 'jesus@gmail.com', 'Madero 300');
GO

-- ===========================================
-- TABLA: Producto
-- ===========================================
INSERT INTO Producto (Nombre, Descripcion, Precio, Stock, Stock_Minimo)
VALUES
('Resistencia 10kΩ', 'Resistencia 1/4W 10k ohm', 2.50, 500, 100),
('Condensador 100nF', 'Capacitor cerámico 100nF', 1.80, 400, 100),
('LED Rojo 5mm', 'LED color rojo 5mm', 1.20, 600, 150),
('Transistor BC547', 'Transistor NPN BC547', 3.00, 300, 50),
('Sensor IR', 'Sensor infrarrojo para detección', 45.00, 80, 20),
('Motor DC 12V', 'Motor eléctrico 12V 10000rpm', 120.00, 50, 10),
('Arduino UNO', 'Placa de desarrollo ATmega328P', 380.00, 25, 5),
('Cables Dupont', 'Juego de cables Dupont macho-hembra', 60.00, 100, 20),
('Protoboard 830 pts', 'Protoboard tamaño estándar', 70.00, 75, 10),
('Multímetro Digital', 'Multímetro portátil básico', 250.00, 40, 5),
('Resistencia 220Ω', 'Resistencia 1/4W 220 ohm', 2.00, 450, 80),
('Display 7 segmentos', 'Display 7 segmentos rojo común cátodo', 15.00, 120, 20),
('Sensor Ultrasonico HC-SR04', 'Sensor distancia por ultrasonido', 80.00, 60, 10),
('Relay 5V', 'Módulo relay 1 canal 5V', 35.00, 70, 15),
('ESP32', 'Microcontrolador WiFi+Bluetooth', 250.00, 30, 5),
('Potenciómetro 10k', 'Potenciómetro ajustable 10k ohm', 8.00, 200, 40),
('Cautín 60W', 'Cautín eléctrico con punta fina', 180.00, 25, 5),
('Sensor de temperatura LM35', 'Sensor de temperatura analógico', 25.00, 100, 20),
('Cable USB A-B', 'Cable USB para Arduino', 40.00, 150, 30),
('Fuente de poder 12V 2A', 'Adaptador AC/DC 12V 2A', 150.00, 35, 5);
GO

-- ===========================================
-- TABLA: Compra (10 compras de ejemplo)
-- ===========================================
INSERT INTO Compra (ID_Cliente, ID_Usuario, Fecha, Descuento, Total, Comprobante)
VALUES
(1, 2, GETDATE(), 0, 120.00, 'Ticket001.pdf'),
(2, 3, GETDATE(), 10.00, 370.00, 'Ticket002.pdf'),
(3, 4, GETDATE(), 0, 85.00, 'Ticket003.pdf'),
(4, 5, GETDATE(), 5.00, 560.00, 'Ticket004.pdf'),
(5, 2, GETDATE(), 0, 42.00, 'Ticket005.pdf'),
(6, 3, GETDATE(), 0, 750.00, 'Ticket006.pdf'),
(7, 4, GETDATE(), 20.00, 1500.00, 'Ticket007.pdf'),
(8, 5, GETDATE(), 0, 40.00, 'Ticket008.pdf'),
(9, 3, GETDATE(), 0, 320.00, 'Ticket009.pdf'),
(10, 2, GETDATE(), 15.00, 900.00, 'Ticket010.pdf');
GO

-- ===========================================
-- TABLA: Detalle_Compra
-- ===========================================
INSERT INTO Detalle_Compra (ID_Compra, ID_Producto, Cantidad, Precio_Unitario)
VALUES
(1, 1, 20, 2.50),
(1, 3, 10, 1.20),
(2, 7, 1, 380.00),
(2, 19, 1, 40.00),
(3, 5, 2, 45.00),
(4, 6, 3, 120.00),
(4, 10, 1, 250.00),
(5, 15, 2, 250.00),
(6, 14, 5, 35.00),
(6, 13, 2, 80.00),
(7, 7, 2, 380.00),
(7, 16, 1, 180.00),
(8, 19, 1, 40.00),
(9, 18, 8, 25.00),
(10, 20, 6, 150.00);
GO

---------PROCEDIMIENTOS ALMACENADOS---------
--------------------------------------------
---LOGIN---
IF OBJECT_ID('sp_LoginGeneral', 'P') IS NOT NULL
    DROP PROCEDURE sp_LoginGeneral;
GO

CREATE PROCEDURE sp_LoginGeneral
    @Nombre_Usuario NVARCHAR(50),
    @Contrasena NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Rol NVARCHAR(30);

    -- Buscar si existe el usuario y obtener su rol
    SELECT 
        @Rol = Rol
    FROM Usuario
    WHERE Nombre_Usuario = @Nombre_Usuario
      AND Contrasena = @Contrasena;

    IF @Rol IS NOT NULL
    BEGIN
        -- Si existe, devolver toda la información del usuario
        SELECT 
            ID_Usuario,
            Nombre_Usuario,
            Nombre_Completo,
            Email,
            Rol
        FROM Usuario
        WHERE Nombre_Usuario = @Nombre_Usuario;
    END
    ELSE
    BEGIN
        -- Si no existe, devolver un mensaje de error
        SELECT 'Credenciales incorrectas.' AS MensajeError;
    END
END;
GO

---------------------------------
--------REGISTAR CLIENTE---------
---------------------------------
CREATE PROCEDURE sp_RegistrarCliente
    @Nombre_Usuario NVARCHAR(50),
    @Contrasena NVARCHAR(100),
    @Nombre_Completo NVARCHAR(100),
    @Email NVARCHAR(100),
    @Direccion NVARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM Cliente WHERE Nombre_Usuario = @Nombre_Usuario)
    BEGIN
        SELECT 'El cliente ya existe.' AS Mensaje;
        RETURN;
    END

    INSERT INTO Cliente (Nombre_Usuario, Contrasena, Nombre_Completo, Email, Direccion)
    VALUES (@Nombre_Usuario, @Contrasena, @Nombre_Completo, @Email, @Direccion);

    SELECT 'Cliente registrado correctamente.' AS Mensaje;
END;
GO

-------------------------------
-------REGISTRAR COMPRA--------
-------------------------------
CREATE PROCEDURE sp_RegistrarCompra
    @ID_Cliente INT,
    @ID_Usuario INT,
    @Descuento DECIMAL(10,2),
    @Total DECIMAL(10,2),
    @Comprobante NVARCHAR(200)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Compra (ID_Cliente, ID_Usuario, Fecha, Descuento, Total, Comprobante)
    VALUES (@ID_Cliente, @ID_Usuario, GETDATE(), @Descuento, @Total, @Comprobante);

    SELECT SCOPE_IDENTITY() AS ID_Compra;  -- Devuelve el ID para usarlo en los detalles
END;
GO

ALTER PROCEDURE sp_RegistrarCompra
    @ID_Cliente INT,
    @ID_Usuario INT,
    @Descuento DECIMAL(10,2),
    @Total DECIMAL(10,2),
    @Comprobante NVARCHAR(200),
    @ID_Compra INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Compra (ID_Cliente, ID_Usuario, Fecha, Descuento, Total, Comprobante)
    VALUES (@ID_Cliente, @ID_Usuario, GETDATE(), @Descuento, @Total, @Comprobante);

    SET @ID_Compra = SCOPE_IDENTITY();
END;
GO

--------------------
---DETALLE COMPRA---
--------------------
CREATE PROCEDURE sp_RegistrarDetalleCompra
    @ID_Compra INT,
    @ID_Producto INT,
    @Cantidad INT,
    @Precio_Unitario DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Detalle_Compra (ID_Compra, ID_Producto, Cantidad, Precio_Unitario)
    VALUES (@ID_Compra, @ID_Producto, @Cantidad, @Precio_Unitario);
END;
GO

ALTER PROCEDURE sp_RegistrarDetalleCompra
    @ID_Compra INT,
    @ID_Producto INT,
    @Cantidad INT,
    @Precio_Unitario DECIMAL(10,2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @StockActual INT, @StockMinimo INT;

    SELECT @StockActual = Stock, @StockMinimo = Stock_Minimo
    FROM Producto
    WHERE ID_Producto = @ID_Producto;

    IF @StockActual IS NULL
    BEGIN
        RAISERROR('El producto no existe.', 16, 1);
        RETURN;
    END

    IF @Cantidad > @StockActual
    BEGIN
        RAISERROR('No hay suficiente stock disponible.', 16, 1);
        RETURN;
    END

    IF (@StockActual - @Cantidad) < @StockMinimo
    BEGIN
        RAISERROR('No se puede realizar la venta: el stock quedaría por debajo del mínimo.', 16, 1);
        RETURN;
    END

    -- Registrar detalle
    INSERT INTO Detalle_Compra (ID_Compra, ID_Producto, Cantidad, Precio_Unitario)
    VALUES (@ID_Compra, @ID_Producto, @Cantidad, @Precio_Unitario);

    -- Actualizar stock
    UPDATE Producto
    SET Stock = Stock - @Cantidad
    WHERE ID_Producto = @ID_Producto;
END;
GO

----------------------
---ACTUALIZAR STOCK---
----------------------
CREATE PROCEDURE sp_ActualizarStock
    @ID_Producto INT,
    @CantidadVendida INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Producto
    SET Stock = Stock - @CantidadVendida
    WHERE ID_Producto = @ID_Producto;
END;
GO

---PRODUCTOS DISPONIBLES---
---------------------------
CREATE PROCEDURE sp_ListarProductosDisponibles
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ID_Producto,
        Nombre,
        Descripcion,
        Precio,
        Stock,
        Stock_Minimo
    FROM Producto
    WHERE Stock > 0
    ORDER BY ID_Producto ASC;
END;
GO
----------------------------------
---------AGREGAR PRODUCTO---------
----------------------------------
CREATE PROCEDURE sp_AgregarProducto
    @Nombre NVARCHAR(100),
    @Descripcion NVARCHAR(200),
    @Precio DECIMAL(10,2),
    @Stock INT,
    @Stock_Minimo INT
AS
BEGIN
    INSERT INTO Producto (Nombre, Descripcion, Precio, Stock, Stock_Minimo)
    VALUES (@Nombre, @Descripcion, @Precio, @Stock, @Stock_Minimo);
END;
GO
----------------------------------
---------EDITAR PRODUCTO----------
----------------------------------
CREATE PROCEDURE sp_EditarProducto
    @ID_Producto INT,
    @Nombre NVARCHAR(100),
    @Descripcion NVARCHAR(200),
    @Precio DECIMAL(10,2),
    @Stock INT
AS
BEGIN
    UPDATE Producto
    SET Nombre = @Nombre,
        Descripcion = @Descripcion,
        Precio = @Precio,
        Stock = @Stock
    WHERE ID_Producto = @ID_Producto;
END;
GO
ALTER PROCEDURE sp_EditarProducto
    @ID_Producto INT,
    @Nombre NVARCHAR(100),
    @Descripcion NVARCHAR(200),
    @Precio DECIMAL(10,2),
    @Stock INT,
    @Stock_Minimo INT
AS
BEGIN
    UPDATE Producto
    SET Nombre = @Nombre,
        Descripcion = @Descripcion,
        Precio = @Precio,
        Stock = @Stock,
        Stock_Minimo = @Stock_Minimo
    WHERE ID_Producto = @ID_Producto;
END;
GO
----------------------------------
---------ELIMINAR PRODUCTO----------
----------------------------------
CREATE PROCEDURE sp_EliminarProducto
    @ID_Producto INT
AS
BEGIN
    DELETE FROM Producto
    WHERE ID_Producto = @ID_Producto;
END;
GO

------------------------------------
----------LISTAR CLIENTES-----------
------------------------------------
CREATE PROCEDURE sp_ListarClientes
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ID_Cliente,
        Nombre_Usuario,
        Nombre_Completo,
        Email,
        Direccion
    FROM Cliente
    ORDER BY ID_Cliente asc;
END;
GO

CREATE PROCEDURE sp_ListarProductosVenta
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        ID_Producto,
        Nombre,
        Descripcion,
        Precio,
        Stock,
        Stock_Minimo
    FROM Producto
    WHERE Stock > Stock_Minimo
    ORDER BY ID_Producto ASC;
END;
GO




SELECT * FROM Cliente
SELECT * FROM Usuario --ES EL EMPLEADO
SELECT * FROM Producto
SELECT * FROM Compra
SELECT * FROM Detalle_Compra



