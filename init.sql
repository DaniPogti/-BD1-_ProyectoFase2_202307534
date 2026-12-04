CREATE DATABASE ComercialLaEstrella;
GO

USE ComercialLaEstrella;
GO

-- =================================================================
-- CREACIÓN DE TABLAS (Migradas a T-SQL para SQL Server 2022)
-- =================================================================

CREATE TABLE cargo (
    id_cargo INT NOT NULL,
    nombre   VARCHAR(100) NOT NULL,
    CONSTRAINT cargo_pk PRIMARY KEY ( id_cargo )
);

CREATE TABLE categoria (
    id_categoria INT NOT NULL,
    nombre       VARCHAR(100) NOT NULL,
    CONSTRAINT categoria_pk PRIMARY KEY ( id_categoria )
);

CREATE TABLE pais (
    id_pais INT NOT NULL,
    nombre  VARCHAR(100) NOT NULL,
    CONSTRAINT pais_pk PRIMARY KEY ( id_pais )
);

CREATE TABLE departamento (
    id_departamento INT NOT NULL,
    nombre          VARCHAR(100) NOT NULL,
    pais_id_pais    INT NOT NULL,
    CONSTRAINT departamento_pk PRIMARY KEY ( id_departamento ),
    CONSTRAINT departamento_pais_fk FOREIGN KEY ( pais_id_pais ) REFERENCES pais ( id_pais )
);

CREATE TABLE municipio (
    id_municipio                 INT NOT NULL,
    nombre                       VARCHAR(100) NOT NULL,
    departamento_id_departamento INT NOT NULL,
    CONSTRAINT municipio_pk PRIMARY KEY ( id_municipio ),
    CONSTRAINT municipio_departamento_fk FOREIGN KEY ( departamento_id_departamento ) REFERENCES departamento ( id_departamento )
);

CREATE TABLE persona (
    id_persona             INT NOT NULL,
    nombre                 VARCHAR(100) NOT NULL,
    apellido               VARCHAR(100) NOT NULL,
    telefono               VARCHAR(20) NOT NULL,
    correo                 VARCHAR(100) NOT NULL,
    direccion              VARCHAR(100) NOT NULL,
    municipio_id_municipio INT NOT NULL,
    CONSTRAINT persona_pk PRIMARY KEY ( id_persona ),
    CONSTRAINT persona_municipio_fk FOREIGN KEY ( municipio_id_municipio ) REFERENCES municipio ( id_municipio )
);

CREATE TABLE tipo_identificacion (
    id_tipo_identificacion INT NOT NULL,
    nombre                 VARCHAR(100) NOT NULL,
    CONSTRAINT tipo_identificacion_pk PRIMARY KEY ( id_tipo_identificacion )
);

CREATE TABLE cliente (
    id_cliente         INT NOT NULL,
    num_identificacion VARCHAR(50) NOT NULL,
    persona_id_persona INT NOT NULL,
    id_tipo_ident      INT NOT NULL,
    CONSTRAINT cliente_pk PRIMARY KEY ( id_cliente ),
    CONSTRAINT cliente_persona_fk FOREIGN KEY ( persona_id_persona ) REFERENCES persona ( id_persona ),
    CONSTRAINT cliente_tipo_identificacion_fk FOREIGN KEY ( id_tipo_ident ) REFERENCES tipo_identificacion ( id_tipo_identificacion )
);

CREATE TABLE tipo_tienda (
    id_tipo_tienda         INT NOT NULL,
    nombre                 VARCHAR(100) NOT NULL,
    CONSTRAINT tipo_tienda_pk PRIMARY KEY ( id_tipo_tienda )
    );

CREATE TABLE tienda (
    id_tienda                  INT NOT NULL,
    nombre                     VARCHAR(100) NOT NULL,
    direccion                  VARCHAR(200) NOT NULL,
    telefono                   VARCHAR(20) NOT NULL,
    municipio_id_municipio     INT NOT NULL,
    tipo_tienda_id_tipo_tienda INT NOT NULL,
    CONSTRAINT tienda_pk PRIMARY KEY ( id_tienda ),
    CONSTRAINT tienda_municipio_fk FOREIGN KEY ( municipio_id_municipio ) REFERENCES municipio ( id_municipio ),
    CONSTRAINT tienda_tipo_tienda_fk FOREIGN KEY ( tipo_tienda_id_tipo_tienda ) REFERENCES tipo_tienda ( id_tipo_tienda )
);

CREATE TABLE empleado (
    id_empleado        INT NOT NULL,
    fecha_contratacion DATE NOT NULL,
    persona_id_persona INT NOT NULL,
    cargo_id_cargo     INT NOT NULL,
    tienda_id_tienda   INT NOT NULL,
    CONSTRAINT empleado_pk PRIMARY KEY ( id_empleado ),
    CONSTRAINT empleado_cargo_fk FOREIGN KEY ( cargo_id_cargo ) REFERENCES cargo ( id_cargo ),
    CONSTRAINT empleado_persona_fk FOREIGN KEY ( persona_id_persona ) REFERENCES persona ( id_persona ),
    CONSTRAINT empleado_tienda_fk FOREIGN KEY ( tienda_id_tienda ) REFERENCES tienda ( id_tienda )
);

CREATE TABLE marca (
    id_marca INT NOT NULL,
    nombre   VARCHAR(100) NOT NULL,
    CONSTRAINT marca_pk PRIMARY KEY ( id_marca )
);

CREATE TABLE producto (
    id_producto            INT NOT NULL,
    nombre                 VARCHAR(100) NOT NULL,
    descripcion            VARCHAR(300) NOT NULL,
    categoria_id_categoria INT NOT NULL,
    marca_id_marca         INT NOT NULL,
    CONSTRAINT producto_pk PRIMARY KEY ( id_producto ),
    CONSTRAINT producto_categoria_fk FOREIGN KEY ( categoria_id_categoria ) REFERENCES categoria ( id_categoria ),
    CONSTRAINT producto_marca_fk FOREIGN KEY ( marca_id_marca ) REFERENCES marca ( id_marca )
);

CREATE TABLE catalogo_producto (
    precio_vigente       DECIMAL(10, 2) NOT NULL,
    existencia_actual    INT NOT NULL,
    tienda_id_tienda     INT NOT NULL,
    producto_id_producto INT NOT NULL,
    CONSTRAINT catalogo_producto_pk PRIMARY KEY ( tienda_id_tienda, producto_id_producto ),
    CONSTRAINT catalogo_producto_producto_fk FOREIGN KEY ( producto_id_producto ) REFERENCES producto ( id_producto ),
    CONSTRAINT catalogo_producto_tienda_fk FOREIGN KEY ( tienda_id_tienda ) REFERENCES tienda ( id_tienda )
);

CREATE TABLE estado_venta (
    id_estado_venta INT NOT NULL,
    nombre          VARCHAR(100) NOT NULL,
    CONSTRAINT estado_venta_pk PRIMARY KEY ( id_estado_venta )
);

CREATE TABLE venta (
    id_venta                     INT NOT NULL,
    fecha                        DATE NOT NULL,
    tienda_id_tienda             INT NOT NULL,
    empleado_id_empleado         INT NOT NULL,
    cliente_id_cliente           INT NOT NULL,
    estado_venta_id_estado_venta INT NOT NULL,
    CONSTRAINT venta_pk PRIMARY KEY ( id_venta ),
    CONSTRAINT venta_cliente_fk FOREIGN KEY ( cliente_id_cliente ) REFERENCES cliente ( id_cliente ),
    CONSTRAINT venta_empleado_fk FOREIGN KEY ( empleado_id_empleado ) REFERENCES empleado ( id_empleado ),
    CONSTRAINT venta_estado_venta_fk FOREIGN KEY ( estado_venta_id_estado_venta ) REFERENCES estado_venta ( id_estado_venta ),
    CONSTRAINT venta_tienda_fk FOREIGN KEY ( tienda_id_tienda ) REFERENCES tienda ( id_tienda )
);

CREATE TABLE desglose_venta (
    cantidad             INT NOT NULL,
    precio_unitario      DECIMAL(10, 2) NOT NULL,
    subtotal             DECIMAL(10, 2) NOT NULL,
    venta_id_venta       INT NOT NULL,
    producto_id_producto INT NOT NULL,
    CONSTRAINT desglose_venta_pk PRIMARY KEY ( venta_id_venta, producto_id_producto ),
    CONSTRAINT desglose_venta_producto_fk FOREIGN KEY ( producto_id_producto ) REFERENCES producto ( id_producto ),
    CONSTRAINT desglose_venta_venta_fk FOREIGN KEY ( venta_id_venta ) REFERENCES venta ( id_venta )
);

CREATE TABLE metodo_pago (
    id_metodo_pago INT NOT NULL,
    nombre         VARCHAR(50) NOT NULL,
    CONSTRAINT metodo_pago_pk PRIMARY KEY ( id_metodo_pago )
);

CREATE TABLE pago (
    id_pago                    INT NOT NULL,
    monto_pago                 DECIMAL(10, 2) NOT NULL,
    venta_id_venta             INT NOT NULL,
    metodo_pago_id_metodo_pago INT NOT NULL,
    CONSTRAINT pago_pk PRIMARY KEY ( id_pago ),
    CONSTRAINT pago_metodo_pago_fk FOREIGN KEY ( metodo_pago_id_metodo_pago ) REFERENCES metodo_pago ( id_metodo_pago ),
    CONSTRAINT pago_venta_fk FOREIGN KEY ( venta_id_venta ) REFERENCES venta ( id_venta )
);

-- =================================================================
-- RESTRICCIONES DE INTEGRIDAD (REGLAS DE NEGOCIO OBLIGATORIAS)
-- =================================================================
-- La fecha de contratación no puede ser posterior a la fecha actual
ALTER TABLE empleado ADD CONSTRAINT chk_fecha_contratacion CHECK (fecha_contratacion <= GETDATE());

-- El precio vigente debe ser mayor que cero y la existencia no negativa
ALTER TABLE catalogo_producto ADD CONSTRAINT chk_precio_vigente CHECK (precio_vigente > 0);
ALTER TABLE catalogo_producto ADD CONSTRAINT chk_existencia CHECK (existencia_actual >= 0);

-- La cantidad vendida y el precio unitario deben ser mayores que cero
ALTER TABLE desglose_venta ADD CONSTRAINT chk_cantidad_vendida CHECK (cantidad > 0);
ALTER TABLE desglose_venta ADD CONSTRAINT chk_precio_unitario CHECK (precio_unitario > 0);

-- El monto de un pago debe ser mayor que cero
ALTER TABLE pago ADD CONSTRAINT chk_monto_pago CHECK (monto_pago > 0);

-- =================================================================
-- VISTAS ANALÍTICAS
-- =================================================================

-- 1. Vista_Ventas_Ubicacion

GO
CREATE VIEW Vista_Ventas_Ubicacion AS
SELECT 
       t.nombre AS Tienda,
       m.nombre AS Municipio,
       d.nombre AS Departamento,
       p.nombre AS Pais,
       COUNT(v.id_venta) AS Cantidad_Ventas,
       ISNULL(SUM(dv.subtotal), 0) AS Total_Facturado
FROM venta v
INNER JOIN tienda t ON v.tienda_id_tienda = t.id_tienda
INNER JOIN municipio m ON t.municipio_id_municipio = m.id_municipio 
INNER JOIN departamento d ON m.departamento_id_departamento = d.id_departamento
INNER JOIN pais p ON d.pais_id_pais = p.id_pais
INNER JOIN estado_venta ev ON v.estado_venta_id_estado_venta = ev.id_estado_venta
LEFT JOIN desglose_venta dv ON v.id_venta = dv.venta_id_venta
WHERE UPPER(ev.nombre) != 'ANULADA'
GROUP BY t.nombre, m.nombre, d.nombre, p.nombre
ORDER BY Tienda DESC;
GO

-- 2. Vista_Top_Productos

CREATE VIEW Vista_Top_Productos AS
SELECT
    prod.id_producto AS Codigo_Producto,
    prod.nombre AS Nombre_Producto,
    cat.nombre AS Categoria,
    mar.nombre AS Marca,
    ISNULL(SUM(dv.cantidad), 0) AS Unidades_Vendidas,
    ISNULL(SUM(dv.subtotal), 0) AS Monto_Generado
FROM desglose_venta dv
INNER JOIN producto prod ON dv.producto_id_producto = prod.id_producto
INNER JOIN categoria cat ON prod.categoria_id_categoria = cat.id_categoria
INNER JOIN marca mar ON prod.marca_id_marca = mar.id_marca
INNER JOIN venta v ON dv.venta_id_venta = v.id_venta
INNER JOIN estado_venta ev ON v.estado_venta_id_estado_venta = ev.id_estado_venta
WHERE UPPER(ev.nombre) != 'ANULADA' -- Upper es para evitar problemas con mayúsculas y minúsculas y != 'anulada' es para excluir ventas anuladas
GROUP BY prod.id_producto, prod.nombre, cat.nombre, mar.nombre
ORDER BY Codigo_Producto DESC;
GO

-- 3. Vista_Saldos_Pendientes

CREATE VIEW Vista_Saldos_Pendientes AS
SELECT
    v.id_venta,
    (SELECT ISNULL(SUM(subtotal), 0) FROM desglose_venta WHERE venta_id_venta = v.id_venta) AS Total_Venta,
    (SELECT ISNULL(SUM(monto_pago), 0) FROM pago WHERE venta_id_venta = v.id_venta) AS Total_Pagado,
    ((SELECT ISNULL(SUM(subtotal), 0) FROM desglose_venta WHERE venta_id_venta = v.id_venta) - 
    (SELECT ISNULL(SUM(monto_pago), 0) FROM pago WHERE venta_id_venta = v.id_venta)) AS Saldo_Pendiente
FROM venta v
INNER JOIN estado_venta ev ON v.estado_venta_id_estado_venta = ev.id_estado_venta
WHERE UPPER(ev.nombre) = 'REGISTRADA' -- es para incluir solo ventas pendientes
ORDER BY Total_Venta DESC;
GO

-- =================================================================
-- TRIGGERS (Reglas de Negocio a nivel de Motor)
-- =================================================================

-- 1. Trigger de Protección de Inventario
CREATE TRIGGER Insert_Detalle
ON desglose_venta
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @producto_id INT, @venta_id INT, @cantidad_solicitada INT;
    DECLARE @tienda_id INT, @existencia_actual INT;

    -- Obtener datos del detalle recién insertado
    SELECT @producto_id = producto_id_producto, @venta_id = venta_id_venta, @cantidad_solicitada = cantidad FROM inserted;

    -- Encontrar a qué tienda pertenece esta venta
    SELECT @tienda_id = tienda_id_tienda FROM venta WHERE id_venta = @venta_id;

    -- Consultar la existencia actual en el catálogo para esa tienda
    SELECT @existencia_actual = existencia_actual 
    FROM catalogo_producto 
    WHERE producto_id_producto = @producto_id AND tienda_id_tienda = @tienda_id;

    -- Validar stock
    IF @existencia_actual IS NULL OR @cantidad_solicitada > @existencia_actual
    BEGIN
        RAISERROR ('Stock insuficiente', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
    ELSE
    BEGIN
        -- Descontar automáticamente del inventario
        UPDATE catalogo_producto
        SET existencia_actual = existencia_actual - @cantidad_solicitada
        WHERE producto_id_producto = @producto_id AND tienda_id_tienda = @tienda_id;
    END
END;
GO

-- 2. Trigger de Estado Automático de Venta
CREATE TRIGGER Insert_Pago
ON pago
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @venta_id INT;
    DECLARE @total_venta DECIMAL(10,2), @total_pagado DECIMAL(10,2);
    DECLARE @estado_pagada_id INT;

    -- Obtener la venta a la que se le hizo el pago
    SELECT @venta_id = venta_id_venta FROM inserted;

    -- Buscar dinámicamente el ID del estado "PAGADA"
    SELECT @estado_pagada_id = id_estado_venta FROM estado_venta WHERE UPPER(nombre) = 'PAGADA';

    -- Calcular el total de la venta (suma de subtotales)
    SELECT @total_venta = ISNULL(SUM(subtotal), 0) FROM desglose_venta WHERE venta_id_venta = @venta_id;

    -- Calcular el total pagado hasta el momento
    SELECT @total_pagado = ISNULL(SUM(monto_pago), 0) FROM pago WHERE venta_id_venta = @venta_id;

    -- Validar si se alcanzó el monto total
    IF @total_pagado >= @total_venta AND @total_venta > 0
    BEGIN
        UPDATE venta
        SET estado_venta_id_estado_venta = @estado_pagada_id
        WHERE id_venta = @venta_id;
    END
END;
GO