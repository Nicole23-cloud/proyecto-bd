-- 1. PERFILADO EN ORIGEN (OLIST_DATABASE) Y PRUEBA T-01 (RNF-01)
USE OLIST_DATABASE;
GO

SELECT 'olist_customers_dataset' AS Tabla, COUNT_BIG(*) AS Total_Registros FROM dbo.olist_customers_dataset
UNION ALL
SELECT 'olist_products_dataset', COUNT_BIG(*) FROM dbo.olist_products_dataset
UNION ALL
SELECT 'olist_sellers_dataset', COUNT_BIG(*) FROM dbo.olist_sellers_dataset
UNION ALL
SELECT 'olist_orders_dataset', COUNT_BIG(*) FROM dbo.olist_orders_dataset
UNION ALL
SELECT 'olist_order_items_dataset', COUNT_BIG(*) FROM dbo.olist_order_items_dataset;

SELECT
    COUNT_BIG(*) AS total_items_entregados,
    SUM(CASE WHEN i.price < 0 THEN 1 ELSE 0 END) AS precios_negativos,
    SUM(CASE WHEN i.freight_value < 0 THEN 1 ELSE 0 END) AS fletes_negativos,
    SUM(CASE WHEN i.price IS NULL THEN 1 ELSE 0 END) AS precios_nulos,
    SUM(CASE WHEN i.freight_value IS NULL THEN 1 ELSE 0 END) AS fletes_nulos
FROM dbo.olist_order_items_dataset i
INNER JOIN dbo.olist_orders_dataset o ON i.order_id = o.order_id
WHERE o.order_status = 'delivered';
GO

-- 2. VERIFICACIÓN DE DUPLICADOS Y COMPLETITUD EN DATAMART
USE OLIST_DATAMART; -- Cambia a DATAMART_OLIST si tu base tiene ese nombre
GO

IF OBJECT_ID('tempdb..#Resultados_EXP03') IS NOT NULL
    DROP TABLE #Resultados_EXP03;

CREATE TABLE #Resultados_EXP03 (
    iteracion INT,
    latencia_ms DECIMAL(10,2),
    registros_evaluados BIGINT,
    throughput_reg_seg DECIMAL(12,2),
    duplicados_fact INT,
    completitud_pct DECIMAL(5,2)
);

DECLARE @i INT = 1;
DECLARE @t0 DATETIME2(6), @t1 DATETIME2(6);
DECLARE @lat DECIMAL(10,2);
DECLARE @dups INT;
DECLARE @reg_tot BIGINT;
DECLARE @comp DECIMAL(5,2);

WHILE @i <= 5
BEGIN
    SET @t0 = SYSDATETIME();

    SELECT @dups = ISNULL(SUM(cnt), 0)
    FROM (
        SELECT COUNT(*) AS cnt
        FROM dbo.fact_ventas
        GROUP BY id_pedido, numero_item
        HAVING COUNT(*) > 1
    ) d;

    SELECT
        @reg_tot = SUM(total_registros),
        @comp = CAST(AVG(porcentaje_completitud) AS DECIMAL(5,2))
    FROM (
        SELECT
            COUNT(*) AS total_registros,
            (1.0 - (SUM(CASE WHEN nombre_cliente IS NULL OR ciudad IS NULL OR estado IS NULL THEN 1 ELSE 0 END) * 1.0 / NULLIF(COUNT(*), 0))) * 100 AS porcentaje_completitud
        FROM dbo.dim_cliente
        UNION ALL
        SELECT
            COUNT(*),
            (1.0 - (SUM(CASE WHEN seller_id IS NULL OR ciudad IS NULL OR estado IS NULL THEN 1 ELSE 0 END) * 1.0 / NULLIF(COUNT(*), 0))) * 100
        FROM dbo.dim_vendedor
        UNION ALL
        SELECT
            COUNT(*),
            (1.0 - (SUM(CASE WHEN precio IS NULL OR flete IS NULL THEN 1 ELSE 0 END) * 1.0 / NULLIF(COUNT(*), 0))) * 100
        FROM dbo.fact_ventas
    ) q;

    SET @t1 = SYSDATETIME();
    SET @lat = DATEDIFF(MICROSECOND, @t0, @t1) / 1000.0;

    INSERT INTO #Resultados_EXP03
    VALUES (
        @i,
        @lat,
        @reg_tot,
        CASE WHEN @lat > 0 THEN (@reg_tot / (@lat / 1000.0)) ELSE 0 END,
        @dups,
        @comp
    );

    SET @i += 1;
END;

-- Log de corridas EXP-03
SELECT * FROM #Resultados_EXP03 ORDER BY iteracion;

-- Resumen estadístico EXP-03
WITH Stats_EXP03 AS (
    SELECT
        latencia_ms,
        throughput_reg_seg,
        duplicados_fact,
        completitud_pct,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY latencia_ms) OVER () AS p50_latencia_ms
    FROM #Resultados_EXP03
)
SELECT
    COUNT(*) AS repeticiones,
    CAST(MAX(p50_latencia_ms) AS DECIMAL(10,2)) AS p50_latencia_ms,
    CAST(STDEV(latencia_ms) AS DECIMAL(10,2)) AS desv_estandar_latencia_ms,
    CAST(AVG(throughput_reg_seg) AS DECIMAL(12,2)) AS promedio_throughput_reg_seg,
    CAST(STDEV(throughput_reg_seg) AS DECIMAL(12,2)) AS desv_estandar_throughput,
    MAX(duplicados_fact) AS total_duplicados,
    MIN(completitud_pct) AS completitud_minima_pct
FROM Stats_EXP03;
GO