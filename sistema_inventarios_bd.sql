-- ============================================================
-- SISTEMA INTELIGENTE PARA LA GESTIÓN, ANÁLISIS Y PREDICCIÓN
-- DE INVENTARIOS
-- ETAPA 1 - BASE DE DATOS MYSQL
-- Compatible con MySQL 8.x / MariaDB reciente
-- ============================================================

DROP DATABASE IF EXISTS sistema_inventarios;
CREATE DATABASE sistema_inventarios
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE sistema_inventarios;

-- ============================================================
-- 1. ROLES
-- ============================================================
CREATE TABLE rol (
    id_rol INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL UNIQUE,
    descripcion VARCHAR(150),
    estado TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ============================================================
-- 2. USUARIOS
-- ============================================================
CREATE TABLE usuario (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    usuario VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    nombre_completo VARCHAR(120) NOT NULL,
    correo VARCHAR(100),
    id_rol INT NOT NULL,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_rol) REFERENCES rol(id_rol)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 3. CATEGORIAS
-- ============================================================
CREATE TABLE categoria (
    id_categoria INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(80) NOT NULL UNIQUE,
    descripcion VARCHAR(200),
    estado TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ============================================================
-- 4. PROVEEDORES
-- ============================================================
CREATE TABLE proveedor (
    id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
    ruc VARCHAR(11) UNIQUE,
    razon_social VARCHAR(120) NOT NULL,
    contacto VARCHAR(100),
    telefono VARCHAR(20),
    correo VARCHAR(100),
    direccion VARCHAR(200),
    estado TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ============================================================
-- 5. CLIENTES
-- ============================================================
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    documento VARCHAR(20) NOT NULL UNIQUE,
    nombre_completo VARCHAR(120) NOT NULL,
    telefono VARCHAR(20),
    correo VARCHAR(100),
    direccion VARCHAR(200),
    estado TINYINT(1) NOT NULL DEFAULT 1
) ENGINE=InnoDB;

-- ============================================================
-- 6. PRODUCTOS
-- ============================================================
CREATE TABLE producto (
    id_producto INT AUTO_INCREMENT PRIMARY KEY,
    codigo VARCHAR(30) NOT NULL UNIQUE,
    nombre VARCHAR(120) NOT NULL,
    descripcion VARCHAR(255),
    id_categoria INT NOT NULL,
    id_proveedor INT NOT NULL,
    unidad_medida VARCHAR(30) NOT NULL DEFAULT 'UNIDAD',
    precio_compra DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    precio_venta DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    stock INT NOT NULL DEFAULT 0,
    stock_minimo INT NOT NULL DEFAULT 5,
    stock_maximo INT NOT NULL DEFAULT 100,
    estado TINYINT(1) NOT NULL DEFAULT 1,
    fecha_registro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_precio_compra CHECK (precio_compra >= 0),
    CONSTRAINT chk_precio_venta CHECK (precio_venta >= 0),
    CONSTRAINT chk_stock CHECK (stock >= 0),
    CONSTRAINT chk_stock_minimo CHECK (stock_minimo >= 0),
    CONSTRAINT chk_stock_maximo CHECK (stock_maximo >= stock_minimo),

    FOREIGN KEY (id_categoria) REFERENCES categoria(id_categoria)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 7. COMPRAS
-- ============================================================
CREATE TABLE compra (
    id_compra INT AUTO_INCREMENT PRIMARY KEY,
    numero_compra VARCHAR(30) NOT NULL UNIQUE,
    fecha_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_proveedor INT NOT NULL,
    id_usuario INT NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    impuesto DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    estado ENUM('REGISTRADA','ANULADA') NOT NULL DEFAULT 'REGISTRADA',

    FOREIGN KEY (id_proveedor) REFERENCES proveedor(id_proveedor)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 8. DETALLE DE COMPRAS
-- ============================================================
CREATE TABLE detalle_compra (
    id_detalle_compra INT AUTO_INCREMENT PRIMARY KEY,
    id_compra INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) GENERATED ALWAYS AS
        (cantidad * precio_unitario) STORED,

    CONSTRAINT chk_cantidad_compra CHECK (cantidad > 0),
    CONSTRAINT chk_precio_compra_det CHECK (precio_unitario >= 0),

    FOREIGN KEY (id_compra) REFERENCES compra(id_compra)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 9. VENTAS
-- ============================================================
CREATE TABLE venta (
    id_venta INT AUTO_INCREMENT PRIMARY KEY,
    numero_venta VARCHAR(30) NOT NULL UNIQUE,
    fecha_venta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    id_cliente INT NULL,
    id_usuario INT NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    impuesto DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    total DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    metodo_pago ENUM('EFECTIVO','TARJETA','YAPE','PLIN','TRANSFERENCIA') NOT NULL DEFAULT 'EFECTIVO',
    estado ENUM('REGISTRADA','ANULADA') NOT NULL DEFAULT 'REGISTRADA',

    FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
        ON UPDATE CASCADE
        ON DELETE SET NULL,

    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 10. DETALLE DE VENTAS
-- ============================================================
CREATE TABLE detalle_venta (
    id_detalle_venta INT AUTO_INCREMENT PRIMARY KEY,
    id_venta INT NOT NULL,
    id_producto INT NOT NULL,
    cantidad INT NOT NULL,
    precio_unitario DECIMAL(12,2) NOT NULL,
    descuento DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    subtotal DECIMAL(12,2) GENERATED ALWAYS AS
        ((cantidad * precio_unitario) - descuento) STORED,

    CONSTRAINT chk_cantidad_venta CHECK (cantidad > 0),
    CONSTRAINT chk_precio_venta_det CHECK (precio_unitario >= 0),
    CONSTRAINT chk_descuento CHECK (descuento >= 0),

    FOREIGN KEY (id_venta) REFERENCES venta(id_venta)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ============================================================
-- 11. MOVIMIENTOS DE INVENTARIO / KARDEX
-- ============================================================
CREATE TABLE movimiento_inventario (
    id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_movimiento ENUM('ENTRADA','SALIDA','AJUSTE') NOT NULL,
    origen ENUM('COMPRA','VENTA','MANUAL','SISTEMA') NOT NULL,
    referencia VARCHAR(50),
    cantidad INT NOT NULL,
    stock_anterior INT NOT NULL,
    stock_nuevo INT NOT NULL,
    observacion VARCHAR(255),
    id_usuario INT NULL,
    fecha_movimiento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    FOREIGN KEY (id_usuario) REFERENCES usuario(id_usuario)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE=InnoDB;

-- ============================================================
-- 12. PREDICCIONES
-- ============================================================
CREATE TABLE prediccion (
    id_prediccion INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    periodo VARCHAR(20) NOT NULL,
    ventas_historicas INT NOT NULL DEFAULT 0,
    promedio_diario DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    demanda_estimada DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    stock_actual INT NOT NULL DEFAULT 0,
    dias_cobertura DECIMAL(12,2) NULL,
    recomendacion VARCHAR(255),
    fecha_prediccion DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- 13. ALERTAS
-- ============================================================
CREATE TABLE alerta (
    id_alerta INT AUTO_INCREMENT PRIMARY KEY,
    id_producto INT NOT NULL,
    tipo_alerta ENUM('STOCK_CRITICO','STOCK_BAJO','SOBRESTOCK','PROXIMO_AGOTAMIENTO')
        NOT NULL,
    mensaje VARCHAR(255) NOT NULL,
    nivel ENUM('INFO','ADVERTENCIA','CRITICO') NOT NULL DEFAULT 'ADVERTENCIA',
    estado ENUM('PENDIENTE','ATENDIDA') NOT NULL DEFAULT 'PENDIENTE',
    fecha_alerta DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    fecha_atencion DATETIME NULL,

    FOREIGN KEY (id_producto) REFERENCES producto(id_producto)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================
-- INDICES
-- ============================================================
CREATE INDEX idx_producto_nombre ON producto(nombre);
CREATE INDEX idx_producto_categoria ON producto(id_categoria);
CREATE INDEX idx_producto_proveedor ON producto(id_proveedor);
CREATE INDEX idx_compra_fecha ON compra(fecha_compra);
CREATE INDEX idx_venta_fecha ON venta(fecha_venta);
CREATE INDEX idx_movimiento_producto_fecha
    ON movimiento_inventario(id_producto, fecha_movimiento);
CREATE INDEX idx_alerta_estado ON alerta(estado);

-- ============================================================
-- DATOS INICIALES
-- ============================================================

INSERT INTO rol (nombre, descripcion) VALUES
('ADMINISTRADOR', 'Acceso completo al sistema'),
('VENDEDOR', 'Registro y consulta de ventas'),
('ALMACENERO', 'Gestión y control de inventario');

-- Usuario inicial
-- Usuario: admin
-- Contraseña: admin123
-- NOTA: posteriormente implementaremos hash de contraseña desde Java.
INSERT INTO usuario
(usuario, password, nombre_completo, correo, id_rol)
VALUES
('admin', 'admin123', 'Administrador del Sistema', 'admin@sistema.com', 1),
('vendedor', '123456', 'Usuario Vendedor', 'vendedor@sistema.com', 2),
('almacen', '123456', 'Usuario Almacenero', 'almacen@sistema.com', 3);

INSERT INTO categoria (nombre, descripcion) VALUES
('ABARROTES', 'Productos de primera necesidad'),
('BEBIDAS', 'Bebidas y refrescos'),
('LIMPIEZA', 'Productos de limpieza'),
('HIGIENE PERSONAL', 'Productos de higiene personal'),
('LACTEOS', 'Productos lácteos');

INSERT INTO proveedor
(ruc, razon_social, contacto, telefono, correo, direccion)
VALUES
('20100000001', 'Distribuidora Peruana S.A.C.', 'Carlos Perez', '999111222', 'ventas@distribuidora.com', 'Lima'),
('20200000002', 'Comercial Los Andes S.A.C.', 'Maria Lopez', '999333444', 'contacto@andes.com', 'Lima'),
('20300000003', 'Productos del Pacifico S.A.C.', 'Luis Torres', '999555666', 'ventas@pacifico.com', 'Callao');

INSERT INTO cliente
(documento, nombre_completo, telefono, correo, direccion)
VALUES
('00000001', 'Cliente General', '999000000', 'cliente@correo.com', 'Lima'),
('12345678', 'Juan Perez', '999111111', 'juan@gmail.com', 'Lima'),
('87654321', 'Maria Garcia', '999222222', 'maria@gmail.com', 'Lima');

INSERT INTO producto
(codigo, nombre, descripcion, id_categoria, id_proveedor, unidad_medida,
 precio_compra, precio_venta, stock, stock_minimo, stock_maximo)
VALUES
('P001', 'Arroz Costeño 5KG', 'Arroz extra 5 kilogramos', 1, 1, 'UNIDAD',
 18.00, 22.50, 50, 10, 100),

('P002', 'Aceite Primor 1L', 'Aceite vegetal 1 litro', 1, 1, 'UNIDAD',
 8.00, 10.50, 30, 8, 80),

('P003', 'Azucar Rubia 1KG', 'Azucar rubia 1 kilogramo', 1, 2, 'UNIDAD',
 3.20, 4.50, 45, 10, 100),

('P004', 'Gaseosa Inca Kola 1.5L', 'Gaseosa sabor tradicional', 2, 3, 'UNIDAD',
 5.00, 7.00, 25, 8, 60),

('P005', 'Leche Gloria 400g', 'Leche evaporada', 5, 2, 'UNIDAD',
 3.50, 4.80, 40, 10, 80),

('P006', 'Detergente Ariel 1KG', 'Detergente para ropa', 3, 1, 'UNIDAD',
 9.50, 12.50, 20, 5, 50),

('P007', 'Jabon Dove 90g', 'Jabon de tocador', 4, 2, 'UNIDAD',
 3.00, 4.50, 35, 8, 70),

('P008', 'Agua San Luis 625ml', 'Agua mineral sin gas', 2, 3, 'UNIDAD',
 1.50, 2.50, 60, 15, 120);

-- ============================================================
-- TRIGGERS DE INVENTARIO
-- ============================================================

DELIMITER $$

-- ------------------------------------------------------------
-- COMPRA: aumenta stock y registra KARDEX
-- ------------------------------------------------------------
CREATE TRIGGER trg_detalle_compra_after_insert
AFTER INSERT ON detalle_compra
FOR EACH ROW
BEGIN
    DECLARE v_stock_anterior INT;
    DECLARE v_stock_nuevo INT;
    DECLARE v_usuario INT;
    DECLARE v_referencia VARCHAR(50);

    SELECT stock
    INTO v_stock_anterior
    FROM producto
    WHERE id_producto = NEW.id_producto;

    SELECT id_usuario, numero_compra
    INTO v_usuario, v_referencia
    FROM compra
    WHERE id_compra = NEW.id_compra;

    SET v_stock_nuevo = v_stock_anterior + NEW.cantidad;

    UPDATE producto
    SET stock = v_stock_nuevo
    WHERE id_producto = NEW.id_producto;

    INSERT INTO movimiento_inventario
    (id_producto, tipo_movimiento, origen, referencia,
     cantidad, stock_anterior, stock_nuevo, observacion, id_usuario)
    VALUES
    (NEW.id_producto, 'ENTRADA', 'COMPRA', v_referencia,
     NEW.cantidad, v_stock_anterior, v_stock_nuevo,
     'Entrada de mercaderia por compra', v_usuario);
END$$

-- ------------------------------------------------------------
-- VENTA: valida stock antes de vender
-- ------------------------------------------------------------
CREATE TRIGGER trg_detalle_venta_before_insert
BEFORE INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    DECLARE v_stock INT;

    SELECT stock
    INTO v_stock
    FROM producto
    WHERE id_producto = NEW.id_producto
    FOR UPDATE;

    IF v_stock IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El producto no existe.';
    END IF;

    IF v_stock < NEW.cantidad THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock insuficiente para realizar la venta.';
    END IF;
END$$

-- ------------------------------------------------------------
-- VENTA: disminuye stock y registra KARDEX
-- ------------------------------------------------------------
CREATE TRIGGER trg_detalle_venta_after_insert
AFTER INSERT ON detalle_venta
FOR EACH ROW
BEGIN
    DECLARE v_stock_anterior INT;
    DECLARE v_stock_nuevo INT;
    DECLARE v_usuario INT;
    DECLARE v_referencia VARCHAR(50);

    SELECT stock
    INTO v_stock_anterior
    FROM producto
    WHERE id_producto = NEW.id_producto;

    SELECT id_usuario, numero_venta
    INTO v_usuario, v_referencia
    FROM venta
    WHERE id_venta = NEW.id_venta;

    SET v_stock_nuevo = v_stock_anterior - NEW.cantidad;

    UPDATE producto
    SET stock = v_stock_nuevo
    WHERE id_producto = NEW.id_producto;

    INSERT INTO movimiento_inventario
    (id_producto, tipo_movimiento, origen, referencia,
     cantidad, stock_anterior, stock_nuevo, observacion, id_usuario)
    VALUES
    (NEW.id_producto, 'SALIDA', 'VENTA', v_referencia,
     NEW.cantidad, v_stock_anterior, v_stock_nuevo,
     'Salida de mercaderia por venta', v_usuario);
END$$

DELIMITER ;

-- ============================================================
-- PROCEDIMIENTO PARA REGISTRAR UNA VENTA
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_registrar_venta(
    IN p_numero_venta VARCHAR(30),
    IN p_id_cliente INT,
    IN p_id_usuario INT,
    IN p_metodo_pago VARCHAR(20)
)
BEGIN
    INSERT INTO venta
    (numero_venta, id_cliente, id_usuario, metodo_pago)
    VALUES
    (p_numero_venta, p_id_cliente, p_id_usuario, p_metodo_pago);
END$$

DELIMITER ;

-- ============================================================
-- PROCEDIMIENTO PARA AGREGAR DETALLE DE VENTA
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_agregar_detalle_venta(
    IN p_id_venta INT,
    IN p_id_producto INT,
    IN p_cantidad INT,
    IN p_precio_unitario DECIMAL(12,2),
    IN p_descuento DECIMAL(12,2)
)
BEGIN
    INSERT INTO detalle_venta
    (id_venta, id_producto, cantidad, precio_unitario, descuento)
    VALUES
    (p_id_venta, p_id_producto, p_cantidad, p_precio_unitario, p_descuento);

    UPDATE venta
    SET subtotal = (
            SELECT COALESCE(SUM(subtotal),0)
            FROM detalle_venta
            WHERE id_venta = p_id_venta
        ),
        total = (
            SELECT COALESCE(SUM(subtotal),0)
            FROM detalle_venta
            WHERE id_venta = p_id_venta
        )
    WHERE id_venta = p_id_venta;
END$$

DELIMITER ;

-- ============================================================
-- PROCEDIMIENTO PARA GENERAR ALERTAS DE INVENTARIO
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_generar_alertas()
BEGIN

    -- Evitar duplicar alertas pendientes del mismo tipo/producto
    DELETE FROM alerta
    WHERE estado = 'PENDIENTE';

    -- Stock crítico
    INSERT INTO alerta
    (id_producto, tipo_alerta, mensaje, nivel)
    SELECT
        id_producto,
        'STOCK_CRITICO',
        CONCAT(
            'El producto ', nombre,
            ' tiene stock critico de ', stock,
            ' unidades.'
        ),
        'CRITICO'
    FROM producto
    WHERE estado = 1
      AND stock <= FLOOR(stock_minimo / 2);

    -- Stock bajo
    INSERT INTO alerta
    (id_producto, tipo_alerta, mensaje, nivel)
    SELECT
        id_producto,
        'STOCK_BAJO',
        CONCAT(
            'El producto ', nombre,
            ' tiene stock bajo: ', stock,
            ' unidades. Stock minimo: ', stock_minimo
        ),
        'ADVERTENCIA'
    FROM producto
    WHERE estado = 1
      AND stock > FLOOR(stock_minimo / 2)
      AND stock <= stock_minimo;

    -- Sobrestock
    INSERT INTO alerta
    (id_producto, tipo_alerta, mensaje, nivel)
    SELECT
        id_producto,
        'SOBRESTOCK',
        CONCAT(
            'El producto ', nombre,
            ' supera el stock maximo permitido.'
        ),
        'INFO'
    FROM producto
    WHERE estado = 1
      AND stock > stock_maximo;

END$$

DELIMITER ;

-- ============================================================
-- PROCEDIMIENTO DE PREDICCION SIMPLE
-- Basado en ventas de los ultimos 30 dias.
-- La version avanzada se implementara desde Java en la ETAPA 4.
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_generar_predicciones()
BEGIN

    DELETE FROM prediccion;

    INSERT INTO prediccion
    (
        id_producto,
        periodo,
        ventas_historicas,
        promedio_diario,
        demanda_estimada,
        stock_actual,
        dias_cobertura,
        recomendacion
    )
    SELECT
        p.id_producto,
        DATE_FORMAT(CURDATE(), '%Y-%m') AS periodo,
        COALESCE(SUM(dv.cantidad), 0) AS ventas_historicas,

        ROUND(
            COALESCE(SUM(dv.cantidad),0) / 30,
            2
        ) AS promedio_diario,

        ROUND(
            COALESCE(SUM(dv.cantidad),0) / 30 * 30,
            2
        ) AS demanda_estimada,

        p.stock,

        CASE
            WHEN COALESCE(SUM(dv.cantidad),0) = 0 THEN NULL
            ELSE ROUND(
                p.stock /
                (COALESCE(SUM(dv.cantidad),0) / 30),
                2
            )
        END AS dias_cobertura,

        CASE
            WHEN COALESCE(SUM(dv.cantidad),0) = 0
                THEN 'Sin historial suficiente para predecir demanda.'
            WHEN p.stock <= p.stock_minimo
                THEN 'Se recomienda realizar una compra.'
            WHEN p.stock > p.stock_maximo
                THEN 'Existe riesgo de sobrestock.'
            WHEN p.stock /
                 (COALESCE(SUM(dv.cantidad),0) / 30) <= 7
                THEN 'El producto podria agotarse pronto.'
            ELSE
                'Nivel de inventario adecuado.'
        END AS recomendacion

    FROM producto p
    LEFT JOIN detalle_venta dv
        ON dv.id_producto = p.id_producto
    LEFT JOIN venta v
        ON v.id_venta = dv.id_venta
        AND v.fecha_venta >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
        AND v.estado = 'REGISTRADA'

    WHERE p.estado = 1
    GROUP BY p.id_producto, p.stock, p.stock_minimo, p.stock_maximo;

END$$

DELIMITER ;

-- ============================================================
-- VISTAS PARA REPORTES
-- ============================================================

CREATE OR REPLACE VIEW vw_inventario AS
SELECT
    p.id_producto,
    p.codigo,
    p.nombre AS producto,
    c.nombre AS categoria,
    pr.razon_social AS proveedor,
    p.precio_compra,
    p.precio_venta,
    p.stock,
    p.stock_minimo,
    p.stock_maximo,
    CASE
        WHEN p.stock <= FLOOR(p.stock_minimo / 2)
            THEN 'CRITICO'
        WHEN p.stock <= p.stock_minimo
            THEN 'BAJO'
        WHEN p.stock > p.stock_maximo
            THEN 'SOBRESTOCK'
        ELSE 'NORMAL'
    END AS estado_stock,
    ROUND(p.stock * p.precio_compra, 2) AS valor_inventario
FROM producto p
INNER JOIN categoria c
    ON p.id_categoria = c.id_categoria
INNER JOIN proveedor pr
    ON p.id_proveedor = pr.id_proveedor;

CREATE OR REPLACE VIEW vw_kardex AS
SELECT
    m.id_movimiento,
    m.fecha_movimiento,
    p.codigo,
    p.nombre AS producto,
    m.tipo_movimiento,
    m.origen,
    m.referencia,
    m.cantidad,
    m.stock_anterior,
    m.stock_nuevo,
    m.observacion,
    u.nombre_completo AS usuario
FROM movimiento_inventario m
INNER JOIN producto p
    ON m.id_producto = p.id_producto
LEFT JOIN usuario u
    ON m.id_usuario = u.id_usuario
ORDER BY m.fecha_movimiento DESC;

CREATE OR REPLACE VIEW vw_ventas_resumen AS
SELECT
    v.id_venta,
    v.numero_venta,
    v.fecha_venta,
    COALESCE(c.nombre_completo, 'CLIENTE GENERAL') AS cliente,
    u.nombre_completo AS vendedor,
    v.metodo_pago,
    v.subtotal,
    v.impuesto,
    v.total,
    v.estado
FROM venta v
LEFT JOIN cliente c
    ON v.id_cliente = c.id_cliente
INNER JOIN usuario u
    ON v.id_usuario = u.id_usuario;

CREATE OR REPLACE VIEW vw_compras_resumen AS
SELECT
    c.id_compra,
    c.numero_compra,
    c.fecha_compra,
    p.razon_social AS proveedor,
    u.nombre_completo AS usuario,
    c.subtotal,
    c.impuesto,
    c.total,
    c.estado
FROM compra c
INNER JOIN proveedor p
    ON c.id_proveedor = p.id_proveedor
INNER JOIN usuario u
    ON c.id_usuario = u.id_usuario;

-- ============================================================
-- DATOS DE PRUEBA: COMPRA
-- Esto genera movimientos de entrada en el Kardex.
-- ============================================================

INSERT INTO compra
(numero_compra, id_proveedor, id_usuario, subtotal, impuesto, total)
VALUES
('C-000001', 1, 1, 180.00, 32.40, 212.40);

INSERT INTO detalle_compra
(id_compra, id_producto, cantidad, precio_unitario)
VALUES
(1, 10, 18.00),
(1, 20, 8.00);

-- ============================================================
-- DATOS DE PRUEBA: VENTAS
-- Esto genera movimientos de salida en el Kardex.
-- ============================================================

INSERT INTO venta
(numero_venta, id_cliente, id_usuario, subtotal, impuesto, total, metodo_pago)
VALUES
('V-000001', 2, 2, 45.00, 8.10, 53.10, 'EFECTIVO');

INSERT INTO detalle_venta
(id_venta, id_producto, cantidad, precio_unitario, descuento)
VALUES
(1, 2, 2, 22.50, 0.00);

-- ============================================================
-- GENERAR ALERTAS INICIALES
-- ============================================================
CALL sp_generar_alertas();

-- ============================================================
-- GENERAR PREDICCIONES INICIALES
-- ============================================================
CALL sp_generar_predicciones();

-- ============================================================
-- CONSULTAS DE VERIFICACION
-- ============================================================

-- SELECT * FROM usuario;
-- SELECT * FROM producto;
-- SELECT * FROM vw_inventario;
-- SELECT * FROM vw_kardex;
-- SELECT * FROM vw_ventas_resumen;
-- SELECT * FROM vw_compras_resumen;
-- SELECT * FROM alerta;
-- SELECT * FROM prediccion;

-- ============================================================
-- FIN DEL SCRIPT
-- ============================================================
