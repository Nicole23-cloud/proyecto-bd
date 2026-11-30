USE OLIST_DATAMART; -- Cambia a DATAMART_OLIST si tu base tiene ese nombre
GO

SELECT ROUND(SUM(precio), 2) AS ingresos_totales FROM dbo.fact_ventas;
GO

SET NOCOUNT ON;
SET STATISTICS TIME ON;
GO

DECLARE @rep INT = 1;

WHILE @rep <= 5
BEGIN
    PRINT '================ REPETICIÓN N° ' + CAST(@rep AS VARCHAR) + ' ================';

    -- CONTEXTO 1: SIN FILTRO (GLOBAL)
    SELECT ROUND(SUM(precio), 2) AS kpi1_ingresos_totales FROM dbo.fact_ventas;

    SELECT TOP 10 v.seller_id, ROUND(SUM(f.precio), 2) AS ingresos
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.seller_id
    ORDER BY ingresos DESC;

    SELECT p.categoria_ingles, ROUND(SUM(f.precio), 2) AS ingresos
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_producto p ON f.id_producto = p.id_producto
    GROUP BY p.categoria_ingles
    ORDER BY ingresos DESC;

    WITH mensual AS (
        SELECT t.anio, t.mes, SUM(f.precio) AS ingresos
        FROM dbo.fact_ventas f
        INNER JOIN dbo.dim_tiempo t ON f.id_tiempo = t.id_tiempo
        GROUP BY t.anio, t.mes
    )
    SELECT anio, mes, ROUND(ingresos, 2) AS ingresos,
           ROUND((ingresos - LAG(ingresos) OVER (ORDER BY anio, mes)) / NULLIF(LAG(ingresos) OVER (ORDER BY anio, mes), 0) * 100, 2) AS var_pct
    FROM mensual
    ORDER BY anio, mes;

    SELECT v.estado, ROUND(SUM(f.precio), 2) AS ingresos,
           ROUND(SUM(f.precio) * 100.0 / SUM(SUM(f.precio)) OVER(), 2) AS pct_ventas
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    GROUP BY v.estado
    ORDER BY ingresos DESC;

    -- CONTEXTO 2: FILTRO POR AÑO = 2017
    SELECT ROUND(SUM(f.precio), 2) AS ingresos_2017
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_tiempo t ON f.id_tiempo = t.id_tiempo
    WHERE t.anio = 2017;

    -- CONTEXTO 3: FILTRO POR CATEGORÍA = 'sports_leisure'
    SELECT ROUND(SUM(f.precio), 2) AS ingresos_sports
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_producto p ON f.id_producto = p.id_producto
    WHERE p.categoria_ingles = 'sports_leisure';

    -- CONTEXTO 4: FILTRO POR ESTADO = 'SP'
    SELECT ROUND(SUM(f.precio), 2) AS ingresos_sp
    FROM dbo.fact_ventas f
    INNER JOIN dbo.dim_vendedor v ON f.id_vendedor = v.id_vendedor
    WHERE v.estado = 'SP';

    SET @rep = @rep + 1;
END
GO

SET STATISTICS TIME OFF;
GO