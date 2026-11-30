MANUAL DE PROCEDIMIENTO REPRODUCIBLE: SOLUCIÓN BUSINESS INTELLIGENCE (BI)
-
Entorno: Microsoft SQL Server 2022/2025, SQL Server Management Studio (SSMS) y Power BI Desktop

PARTE 1: Preparación del Entorno, Carga ETL y Pruebas en SQL Server
-
==================================================================

Paso 1: Verificar el entorno y los scripts utilizados
Comprobar la instalación operativa de SQL Server, SQL Server Management Studio (SSMS) y Power BI Desktop en la estación de trabajo local (Windows 25H2), cerrando aplicaciones pesadas en segundo plano para garantizar estabilidad en las mediciones.

Clonar o descargar los scripts versionados desde el repositorio oficial de GitHub (BD y DataMart y Evidencias).

Ejecutar en SSMS la consulta de verificación del motor (@@VERSION, SERVERPROPERTY) y confirmar que las bases de datos OLIST_DATABASE y DATAMART_OLIST se encuentren en estado ONLINE.
<img width="471" height="564" alt="image" src="https://github.com/user-attachments/assets/74d7aede-4694-4cb4-97ba-08501960c1f8" />

Descripción: Captura de SSMS mostrando la validación de versión del motor SQL Server, estado ONLINE de la base de datos y ventana "Acerca de Microsoft Power BI Desktop".

==================================================================

Paso 2: Validar e ingestar los datos originales de Olist (OLTP)
Abrir el script OLIST_OLTP_por_lotes (v).sql en SSMS.

Ejecutar la creación de tablas y la carga por lotes de los archivos CSV originales de Olist (customers, products, sellers, orders, order_items, category_translation) hacia la base relacional OLIST_DATABASE.

Ejecutar las consultas de perfilado inicial para corroborar los volúmenes base (99,441 pedidos y 112,650 ítems de pedido).

==================================================================

Paso 3: Construir, asegurar y poblar el Data Mart (DATAMART_OLIST)
Ejecutar el script DDL OLIST_TABLAS_DATAMART (corregido).sql para crear la tabla de hechos dbo.fact_ventas, las cinco dimensiones (dim_cliente, dim_producto, dim_vendedor, dim_tiempo, dim_estado_pedido) y las tablas de control (dbo.auditoria_etl, dbo.errores_etl, dbo.metricas_etl).

Configurar los roles de seguridad RBAC (rol_olist_lectura con permiso SELECT y rol_olist_carga con SELECT, INSERT, UPDATE y restricción DENY DELETE) verificando su aplicación en sys.database_permissions.

Ejecutar el script ETL-OLIST (Corregido).sql e invocar el procedimiento almacenado principal:
---------------------------------------------------------------------------------------------
USE DATAMART_OLIST;

   GO
   
   EXEC dbo.sp_ejecutar_etl_olist;
   
   EXEC dbo.sp_registrar_metricas_etl;
   
---------------------------------------------------------------------------------------------

Verificar en dbo.auditoria_etl que el proceso finalice con estado correcto (110,197 registros de origen entregados y 108,638 registros cargados en fact_ventas) y comprobar la ausencia de claves duplicadas.

<img width="512" height="288" alt="1" src="https://github.com/user-attachments/assets/10417d95-b7c8-4047-b24a-d91d83cad2dd" />

Resultado de SELECT * FROM dbo.auditoria_etl mostrando el estado correcto.

<img width="512" height="288" alt="2" src="https://github.com/user-attachments/assets/e0b6d6d1-8d07-4150-aeb5-0f3bbad86001" />

Consulta de verificación de duplicados en (id_pedido, numero_item) con 0 resultados.

<img width="512" height="288" alt="3" src="https://github.com/user-attachments/assets/2260f48b-e92a-4e58-936b-4d009b031f7d" />

Verificación de permisos RBAC (rol_olist_lectura y rol_olist_carga).

==================================================================

Paso 4: Generar escala sintética (2x) para pruebas de carga

Abrir el script determinista de réplica controlada (Evidencias/Evidencia 3/GENERACION_SINTETICA_2X.sql).

Ejecutar la creación y carga de la tabla espejo dbo.fact_ventas_2x, insertando el volumen original (1x = 108,638 filas) más una segunda copia con sufijo _SINT2X en id_pedido para alcanzar exactamente el doble de registros (2x = 217,276 filas) manteniendo intacta la distribución estadística.

<img width="512" height="273" alt="image" src="https://github.com/user-attachments/assets/b0069239-21c9-499a-ae89-5c659d3bbaff" />

Paso 5: Ejecutar escenarios experimentales T-SQL (EXP-01, EXP-06, EXP-08, EXP-09 y EXP-10)

Latencia y exactitud 1x vs. 2x (EXP-01): Activar SET STATISTICS TIME ON en SSMS y ejecutar cada uno de los 10 KPIs bajo los 4 contextos de filtro (Sin filtro, Año 2017, Categoría sports_leisure, Estado SP). Descartar 1 corrida de calentamiento (warmup) y registrar 5 repeticiones válidas por escala, comprobando que los KPIs aditivos se dupliquen exactamente y los relativos permanezcan idénticos (Diferencia_H3 = 0).

Filtrado temporal e indexación (EXP-06, EXP-08, EXP-09, EXP-10): Activar SET STATISTICS IO ON y SET STATISTICS TIME ON para comparar la consulta mensual histórica (23 filas) frente a la consulta acotada al año 2018 (WHERE t.anio = 2018, 8 filas), así como el rendimiento de índices no agrupados, caché (COUNT_BIG(*)) y funciones de ventana OVER.

<img width="512" height="273" alt="image" src="https://github.com/user-attachments/assets/c5462b8e-a9b5-4b97-9b3f-0e99b6535e52" />

Ejecución de repeticiones en T-SQL con SET STATISTICS TIME ON.

<img width="512" height="273" alt="image" src="https://github.com/user-attachments/assets/53d6821c-ae81-4c2b-9d4c-3d6f1c711ec4" />

Verificación de exactitud 1x vs. 2x (CUMPLE (H3) en KPIs aditivos y porcentuales).

<img width="512" height="273" alt="image" src="https://github.com/user-attachments/assets/8207e401-c54c-4665-abe5-31ec6ceccb01" />

Ejecución del experimento de filtrado temporal (EXP-10) mostrando logical reads y elapsed time.

PARTE 2: Visualización Interactiva y Pruebas de Rendimiento en Power BI
-
==================================================================

Paso 6: Conexión de Power BI Desktop al Data Mart (DATAMART_OLIST)

Abrir Microsoft Power BI Desktop.

Seleccionar Obtener datos $\rightarrow$ SQL Server, ingresar el nombre del servidor local (localhost) y la base de datos DATAMART_OLIST, seleccionando el modo de almacenamiento Import (para la línea base principal) y posteriormente DirectQuery (para el comparativo EXP-11).

Seleccionar la tabla de hechos (fact_ventas) y las cinco tablas dimensionales (dim_cliente, dim_estado_pedido, dim_producto, dim_tiempo, dim_vendedor) y pulsar Cargar.

Ingresar a la Vista de Modelo y verificar que las relaciones de uno a muchos (1:*) con filtro unidireccional desde cada dimensión hacia fact_ventas estén activas y correctamente enlazadas por sus claves sustitutas.

<img width="217" height="301" alt="image" src="https://github.com/user-attachments/assets/7927ecca-d3e9-40ed-b372-1d70dd892d62" />

Panel de Datos de Power BI mostrando las 6 tablas cargadas más la tabla Medidas.

<img width="512" height="343" alt="image" src="https://github.com/user-attachments/assets/521225c5-2015-4a55-a710-4213269a4f9e" />

Vista de Modelo confirmando el esquema en estrella con fact_ventas en el centro.

==================================================================

Paso 7: Creación de Medidas DAX y Cálculo de los 10 KPIs

Crear una tabla dedicada denominada Medidas mediante la opción Especificar datos.

Implementar las fórmulas DAX correspondientes a los 10 indicadores oficiales definidos en la sección 3.4.1:

Ingresos Totales = SUM(fact_ventas[precio])

Articulos Vendidos = SUM(fact_ventas[cantidad_articulos])

Pedidos Entregados = CALCULATE(DISTINCTCOUNT(fact_ventas[id_pedido]), dim_estado_pedido[estado_pedido] = "delivered")

Total Vendedores = DISTINCTCOUNT(dim_vendedor[id_vendedor])

Ingresos Mes Anterior = CALCULATE([Ingresos Totales], DATEADD(dim_tiempo[fecha], -1, MONTH))

Variacion Porcentual Ventas = DIVIDE([Ingresos Totales] - [Ingresos Mes Anterior], [Ingresos Mes Anterior], 0)

Y las medidas de participación porcentual por estado y ranking Top 10.

<img width="512" height="343" alt="image" src="https://github.com/user-attachments/assets/7ae9c119-d610-4031-8613-0804acbfe35f" />

Mostrando la validación visual de las medidas base (Articulos Vendidos, Crecimiento de Ventas (%), Ingresos Mes Anterior, Ingresos Totales, Pedidos Entregados, Porcentaje de Ventas por Estado).

==================================================================

Paso 8: Diseño del Dashboard y Medición en Performance Analyzer (EXP-01 y EXP-11)

Estructurar el lienzo del dashboard (OLIST.pbix) integrando los segmentadores sincronizados (Año, Estado y Categoría en inglés), las tarjetas KPI superiores y los gráficos analíticos (Ingresos por categoría, Mapa geográfico, Evolución mensual, Top 10 vendedores, Treemap de participación por estado y Variación porcentual mensual).

Abrir la pestaña Optimizar -> Analizador de rendimiento (Performance Analyzer) en Power BI Desktop.

Pulsar Iniciar grabación y luego Actualizar objetos visuales bajo los 4 contextos de filtro (Sin filtro, Año 2017, sports_leisure, Estado SP), descartando 1 corrida de calentamiento y registrando 5 repeticiones válidas tanto en modo Import como en DirectQuery.

Guardar el archivo final (OLIST_ACTUALIZADO1.pbix.zip) y subirlo a la carpeta BI/03_PowerBI/ del repositorio en GitHub.

<img width="512" height="287" alt="image" src="https://github.com/user-attachments/assets/aa21c460-df62-4aaa-bde6-3734a4def911" />

Vista completa del dashboard interactivo de Olist en Power BI.

<img width="512" height="389" alt="image" src="https://github.com/user-attachments/assets/be62fdd8-e43f-46fa-b10c-29cb4792ebf5" />

Panel del Analizador de rendimiento mostrando los tiempos de actualización de cada visual en milisegundos (< 500 ms).

PARTE 3: Validación Cruzada y Registro de Resultados
-
==================================================================

Paso 9: Validación cruzada entre SQL Server y Power BI

Contrastar los valores mostrados en las tarjetas y gráficos de Power BI Desktop (sin filtros aplicados) contra los resultados devueltos por las consultas T-SQL en SSMS (dbo.metricas_etl) para garantizar una discrepancia de 0.00:

Ingresos Totales: S/. 13,045,530.90 (13.00 mill. redondeado en tarjeta).

Artículos Vendidos: 108,638 (108 mil en tarjeta).

Pedidos Entregados: 95,127 (95 mil en tarjeta).

Total de Vendedores: 2,970 en dimensión (2,968 con ventas válidas tras exclusión de categorías nulas).

<img width="512" height="72" alt="image" src="https://github.com/user-attachments/assets/2dd36a71-59e2-4a7d-8022-46432e83fa0d" />

Figura 20 mostrando las tarjetas KPI consolidadas de Power BI (13.00 mill., 108 mil, 95 mil, 2.968) validadas contra SQL Server.

==================================================================

Paso 10: Registro de ejecuciones y criterios de aceptación

Documentar cada corrida experimental en la bitácora de ejecución (Sección 6.2 del informe), verificando que se cumplan todos los umbrales establecidos:

H1 / H4 (Latencia): Mediana de consulta SQL (22.99 ms en 1x y 17.86 ms en 2x) y renderizado visual Power BI en modo Import (< 500 ms) por debajo del umbral de 2,000 ms.

H2 (Escalabilidad): Factor de crecimiento $\le 2.0$ al duplicar la tabla de hechos (217,276 filas).

H3 (Consistencia): Diferencia exacta igual a 0.00 entre SQL Server y Power BI en los 10 KPIs.

<img width="548" height="547" alt="image" src="https://github.com/user-attachments/assets/d6494305-27e4-46b1-9a4a-fd13726a3e53" />
