USE OLIST_DATAMART; -- Cambia a DATAMART_OLIST si tu base tiene ese nombre
GO

-- 1. GENERACIÓN DE DATASET SINTÉTICO ESCALADO (2X)
IF OBJECT_ID('dbo.fact_ventas_2x', 'U') IS NOT NULL
    DROP TABLE dbo.fact_ventas_2x;
GO

CREATE TABLE dbo.fact_ventas_2x (
    id_venta_sintetica INT IDENTITY(1,1) PRIMARY KEY,
    id_pedido VARCHAR(50) NOT NULL,
    numero_item INT NOT NULL,
    id_producto INT NOT NULL,
    id_vendedor INT NOT NULL,
    id_cliente INT NOT NULL,
    id_tiempo INT NOT NULL,
    id_estado INT NOT NULL,
    precio DECIMAL(10,2) NOT NULL,
    flete DECIMAL(10,2) NOT NULL,
    cantidad_articulos INT NOT NULL
);
GO

INSERT INTO dbo.fact_ventas_2x (id_pedido, numero_item, id_producto, id_vendedor, id_cliente, id_tiempo, id_estado, precio, flete, cantidad_articulos)
SELECT id_pedido, numero_item, id_producto, id_vendedor, id_cliente, id_tiempo, id_estado, precio, flete, cantidad_articulos
FROM dbo.fact_ventas;

INSERT INTO dbo.fact_ventas_2x (id_pedido, numero_item, id_producto, id_vendedor, id_cliente, id_tiempo, id_estado, precio, flete, cantidad_articulos)
SELECT
    CONCAT(id_pedido, '_SINT2X') AS id_pedido,
    numero_item,
    id_producto,
    id_vendedor,
    id_cliente,
    id_tiempo,
    id_estado,
    precio,
    flete,
    cantidad_articulos
FROM dbo.fact_ventas;
GO

SELECT 'fact_ventas (1x)' AS Escenario, COUNT_BIG(*) AS Total_Registros FROM dbo.fact_ventas
UNION ALL
SELECT 'fact_ventas_2x (2x)', COUNT_BIG(*) FROM dbo.fact_ventas_2x;
GO

-- 2. MEDICIÓN DE LATENCIA Y THROUGHPUT (2 WARMUP + 5 VALIDACIONES POR ESCALA)
IF OBJECT_ID('tempdb..#Resultados_EXP02') IS NOT NULL
    DROP TABLE #Resultados_EXP02;

CREATE TABLE #Resultados_EXP02 (
    id_corrida INT IDENTITY(1,1),
    escala VARCHAR(10),
    tipo_corrida VARCHAR(15),
    numero_iteracion INT,
    filas_procesadas BIGINT,
    latencia_ms DECIMAL(10,2),
    throughput_filas_seg DECIMAL(12,2),
    cpu_ms INT,
    lecturas_logicas BIGINT
);

DECLARE @iter INT = 1;
DECLARE @t_inicio DATETIME2(6);
DECLARE @t_fin DATETIME2(6);
DECLARE @lat_ms DECIMAL(10,2);
DECLARE @filas_1x BIGINT = (SELECT COUNT_BIG(*) FROM dbo.fact_ventas);
DECLARE @filas_2x BIGINT = (SELECT COUNT_BIG(*) FROM dbo.fact_ventas_2x);
DECLARE @cpu_ini INT, @cpu_fin INT;
DECLARE @dummy_sum DECIMAL(18,2);

-- BUCLE ESCENARIO 1X
WHILE @iter <= 7
BEGIN
    SET @cpu_ini = @@CPU_BUSY;
    SET @t_inicio = SYSDATETIME();

    SELECT @dummy_sum = SUM(precio) FROM dbo.fact_ventas;

    SELECT TOP 10 v.seller_id, SUM(f.precio) AS Total_Vendido
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.seller_id
    ORDER BY Total_Vendido DESC;

    SELECT p.categoria_ingles, SUM(f.precio) AS Total_Categoria
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_producto p ON f.id_producto = p.id_producto
    GROUP BY p.categoria_ingles
    ORDER BY Total_Categoria DESC;

    SELECT t.anio, t.mes, SUM(f.precio) AS Ingresos_Mensuales
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_tiempo t ON f.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.mes
    ORDER BY t.anio, t.mes;

    SELECT v.estado, SUM(f.precio) AS Ingresos_Estado
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.estado
    ORDER BY Ingresos_Estado DESC;

    SET @t_fin = SYSDATETIME();
    SET @cpu_fin = @@CPU_BUSY;
    SET @lat_ms = DATEDIFF(MICROSECOND, @t_inicio, @t_fin) / 1000.0;

    INSERT INTO #Resultados_EXP02 (escala, tipo_corrida, numero_iteracion, filas_procesadas, latencia_ms, throughput_filas_seg, cpu_ms, lecturas_logicas)
    VALUES (
        '1x',
        CASE WHEN @iter <= 2 THEN 'WARMUP' ELSE 'VALIDACION' END,
        @iter,
        @filas_1x * 5,
        @lat_ms,
        CASE WHEN @lat_ms > 0 THEN ((@filas_1x * 5) / (@lat_ms / 1000.0)) ELSE 0 END,
        (@cpu_fin - @cpu_ini),
        0
    );

    SET @iter += 1;
END;

-- BUCLE ESCENARIO 2X
SET @iter = 1;
WHILE @iter <= 7
BEGIN
    SET @cpu_ini = @@CPU_BUSY;
    SET @t_inicio = SYSDATETIME();

    SELECT @dummy_sum = SUM(precio) FROM dbo.fact_ventas_2x;

    SELECT TOP 10 v.seller_id, SUM(f.precio) AS Total_Vendido
    FROM dbo.fact_ventas_2x f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.seller_id
    ORDER BY Total_Vendido DESC;

    SELECT p.categoria_ingles, SUM(f.precio) AS Total_Categoria
    FROM dbo.fact_ventas_2x f
    INNER JOIN dbo.dim_producto p ON f.id_producto = p.id_producto
    GROUP BY p.categoria_ingles
    ORDER BY Total_Categoria DESC;

    SELECT t.anio, t.mes, SUM(f.precio) AS Ingresos_Mensuales
    FROM dbo.fact_ventas_2x f
    INNER JOIN dbo.dim_tiempo t ON f.id_tiempo = t.id_tiempo
    GROUP BY t.anio, t.mes
    ORDER BY t.anio, t.mes;

    SELECT v.estado, SUM(f.precio) AS Ingresos_Estado
    FROM dbo.fact_ventas_2x f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.estado
    ORDER BY Ingresos_Estado DESC;

    SET @t_fin = SYSDATETIME();
    SET @cpu_fin = @@CPU_BUSY;
    SET @lat_ms = DATEDIFF(MICROSECOND, @t_inicio, @t_fin) / 1000.0;

    INSERT INTO #Resultados_EXP02 (escala, tipo_corrida, numero_iteracion, filas_procesadas, latencia_ms, throughput_filas_seg, cpu_ms, lecturas_logicas)
    VALUES (
        '2x',
        CASE WHEN @iter <= 2 THEN 'WARMUP' ELSE 'VALIDACION' END,
        @iter,
        @filas_2x * 5,
        @lat_ms,
        CASE WHEN @lat_ms > 0 THEN ((@filas_2x * 5) / (@lat_ms / 1000.0)) ELSE 0 END,
        (@cpu_fin - @cpu_ini),
        0
    );

    SET @iter += 1;
END;

-- 3. LOG DE TODAS LAS CORRIDAS
SELECT * FROM #Resultados_EXP02 ORDER BY escala, numero_iteracion;

-- 4. RESUMEN ESTADÍSTICO (SOLO VALIDACIONES)
WITH Validaciones AS (
    SELECT
        escala,
        latencia_ms,
        throughput_filas_seg,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY latencia_ms) OVER (PARTITION BY escala) AS p50_latencia_ms
    FROM #Resultados_EXP02
    WHERE tipo_corrida = 'VALIDACION'
)
SELECT
    escala,
    COUNT(*) AS repeticiones_validas,
    CAST(MAX(p50_latencia_ms) AS DECIMAL(10,2)) AS p50_latencia_ms,
    CAST(AVG(latencia_ms) AS DECIMAL(10,2)) AS promedio_latencia_ms,
    CAST(STDEV(latencia_ms) AS DECIMAL(10,2)) AS desv_estandar_latencia_ms,
    CAST(AVG(throughput_filas_seg) AS DECIMAL(12,2)) AS promedio_throughput_filas_seg,
    CAST(STDEV(throughput_filas_seg) AS DECIMAL(12,2)) AS desv_estandar_throughput
FROM Validaciones
GROUP BY escala
ORDER BY escala;
GO