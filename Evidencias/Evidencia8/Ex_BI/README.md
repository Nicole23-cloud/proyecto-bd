
# Experimento BI: escalabilidad 1x vs. 2x en SQL Server

Experimento **EXP-01** sobre un datamart en esquema estrella construido con los datos de Olist (comercio electrónico de Brasil) en SQL Server. Se compara el comportamiento de una solución de Business Intelligence con el volumen original de datos (1x) y con una réplica sintética del doble de tamaño (2x).

## Pregunta experimental

¿Sigue respondiendo en tiempo razonable una solución de BI cuando el volumen de datos se duplica, y se mantiene la exactitud de sus KPI?

## Objetivo

Evaluar la escalabilidad frente al volumen de datos de los 10 KPI de un dashboard (ingresos totales, por vendedor, por categoría, evolución mensual, variación porcentual y por estado, entre otros) sobre el datamart `DATAMART_OLIST`.

## Hipótesis

| ID | Hipótesis |
|---|---|
| **H1** | Los 10 KPI responden en menos de 2 segundos. |
| **H2** | El tiempo de respuesta crece de forma lineal o menor al duplicar los datos (factor de crecimiento ≤ 2). |
| **H3 y H4** | Los KPI coinciden exactamente con los de Power BI (diferencia igual a 0). |

## Diseño del experimento

| Elemento | Detalle |
|---|---|
| Solución | Business Intelligence |
| Variable independiente | Escala de los datos: 1x (`fact_ventas`) y 2x (`fact_ventas_2x`) |
| Datos | 1x: 108,638 filas · 2x: 217,276 filas, en esquema estrella |
| Métricas | Latencia (mediana y p95), coeficiente de variación, CPU/RAM y exactitud de los KPI |
| Controles | Misma máquina, un solo usuario, una ejecución de calentamiento descartada y cinco repeticiones válidas |


## Datos

Se usaron seis de los nueve archivos CSV del conjunto de datos de Olist: clientes, productos, vendedores, pedidos, ítems de pedido y traducción de categorías al inglés.

> Los archivos CSV **no se incluyen** en este repositorio por su tamaño. Descárgalos desde [Kaggle: Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) y revisa allí su licencia.



## Cómo reproducirlo

**Requisitos:** SQL Server (se usó la instancia SQLEXPRESS) y SQL Server Management Studio (SSMS).

1. Descarga los CSV de Olist e impórtalos en una base de datos de trabajo (en este experimento, `Prueba2`).
2. Ejecuta los scripts de la carpeta `sql/` en orden numérico:

| Paso | Script | Qué hace |
|---|---|---|
| 1 | `01_crear_datamart.sql` | Crea la base `DATAMART_OLIST`, las cinco dimensiones y la tabla de hechos. |
| 2 | `02_cargar_tablas_fuente.sql` | Copia las seis tablas fuente al datamart con `SELECT * INTO`. |
| 3 | `03_etl_dimensiones.sql` | Carga `dim_producto`, `dim_cliente`, `dim_vendedor`, `dim_tiempo` y `dim_estado_pedido`. |
| 4 | `04_etl_hechos.sql` | Carga `fact_ventas` (una fila por ítem de pedido). |
| 5 | `05_generar_escala_2x.sql` | Crea `fact_ventas_2x` con el doble de registros. |
| 6 | `06_nombres_sinteticos_y_auditoria.sql` | Genera nombres sintéticos y crea la tabla de auditoría `Escalas`. |
| 7 | `07_validacion_escalas.sql` | Compara 1x y 2x (filas, ingresos, pedidos y vendedores). |
| 8 | `08_medicion_kpi.sql` | Ejecuta los 10 KPI y registra la latencia en cada escala. |

El detalle paso a paso, con capturas, está en [`docs/EXP-01_Escalabilidad_BI_1x_vs_2x.docx`](docs/EXP-01_Escalabilidad_BI_1x_vs_2x.docx).

## Resultados de la preparación del entorno

Datamart (escala 1x):

| Tabla | Filas |
|---|---|
| `dim_producto` | 31,621 |
| `dim_cliente` | 96,478 |
| `dim_vendedor` | 2,970 |
| `dim_tiempo` | 612 |
| `dim_estado_pedido` | 8 |
| `fact_ventas` | 108,638 |

Comparación de escalas:

| Métrica | 1x (`fact_ventas`) | 2x (`fact_ventas_2x`) | Factor |
|---|---|---|---|
| Filas | 108,638 | 217,276 | 2.00 |
| Ingresos (suma de `precio`) | 13,045,530.90 | 26,091,061.80 | 2.00 |
| Pedidos únicos | 95,127 | 190,254 | 2.00 |
| Vendedores únicos | 2,912 | 2,912 | 1.00 |

La réplica 2x duplica exactamente las filas, los ingresos y los pedidos únicos, y mantiene los 2,912 vendedores.


## Limitaciones

- La réplica 2x es **sintética**: duplica los datos existentes y no representa nuevos comportamientos de compra.
- Solo hay dos puntos de comparación (1x y 2x), así que no se puede describir una curva de escalabilidad ni extrapolar a volúmenes mucho mayores.
- Se usó una sola máquina y un solo usuario: no se evalúa concurrencia ni cambios de hardware.
- Con cinco repeticiones, las diferencias pequeñas de tiempo pueden deberse a variabilidad o al caché del motor.

