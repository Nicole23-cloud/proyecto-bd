# Experimento: ¿cómo responden las consultas cuando crece el volumen de datos?

Evaluación de consultas analíticas en Databricks al incrementar el volumen de la tabla `gold_ventas` del dataset Olist, de **108,643 a 1,218,643 registros**.

## Pregunta experimental

¿Cómo cambian los tiempos de ejecución de las consultas analíticas y los indicadores de ventas cuando la tabla de ventas pasa de 108,643 a más de un millón de registros?

## Objetivo

Evaluar el rendimiento de la solución Big Data en Databricks ante el incremento progresivo del volumen de datos, mediante registros sintéticos en la tabla de ventas, registrando los tiempos de ejecución de las consultas en cada escenario.

## Hipótesis

Al aumentar el volumen, los tiempos de consulta podrían crecer, pero el procesamiento distribuido de Apache Spark permitiría ejecutarlas en tiempos reducidos, incluso con más de un millón de registros.

## Archivos

| Archivo | Descripción |
|---|---|
| Notebook `Explore simulacro.olist_personal.gold_ventas` | Cuaderno de Databricks con el experimento |
| `LU_EXPERIMENTO.docx` | Informe con el diseño, resultados, análisis, conclusiones y las figuras |
| `README.md` | Este archivo |

## Requisitos

- Workspace de Databricks (entorno Serverless).
- Tabla de entrada: `simulacro.olist_personal.gold_ventas` (108,643 registros).
- PySpark y Spark SQL (incluidos en Databricks).

## Cómo ejecutar

Ejecutar las celdas del notebook en orden:

| Paso | Qué hace |
|---|---|
| 1. Escenario inicial | Calcula registros, ingresos, pedidos únicos y clientes únicos de `gold_ventas` |
| 2. Copia de trabajo | Crea `gold_ventas_experimento` para no modificar la tabla original |
| 3. Etapa 1 | Inserta 10,000 registros sintéticos (total: 118,643) |
| 4. Etapa 2 | Inserta 100,000 registros sintéticos (total: 218,643) |
| 5. Etapa 3 | Inserta 1,000,000 de registros con `crossJoin` (total: 1,218,643) |
| 6. Medición | Tras cada etapa se repiten las mismas consultas y se anota el tiempo de Databricks |

## Metodología

- **Variable independiente:** volumen de datos (108,643; 118,643; 218,643 y 1,218,643 registros).
- **Métricas:** tiempo de ejecución (s), ingresos totales (R$), pedidos únicos y clientes únicos.
- **Consultas:** ingresos (`SUM(price)`), pedidos únicos, clientes únicos y análisis de ingresos por categoría.
- **Controles:** mismo entorno Serverless, misma tabla de trabajo y mismas consultas en todos los escenarios.
- **Datos sintéticos:** se modifican los identificadores de pedido y cliente, el precio varía ±10 % y la fecha se desplaza ligeramente.

## Resultados obtenidos

| Escenario | Registros | Ingresos (R$) | Pedidos únicos | Clientes únicos |
|---|---|---|---|---|
| Inicial | 108,643 | 13,045,215.20 | 95,132 | 95,127 |
| +10 mil | 118,643 | 14,246,834.15 | 105,132 | 105,127 |
| +100 mil | 218,643 | 26,232,060.14 | 205,132 | 205,123 |
| +1 millón | 1,218,643 | 146,398,513.38 | 1,205,132 | 1,205,078 |

| Escenario | Ingresos (s) | Pedidos (s) | Clientes (s) | Categoría (s) |
|---|---|---|---|---|
| Inicial | 1.532 | 1.551 | 1.527 | 1.427 |
| +10 mil | 1.617 | 2.770 | 1.512 | 1.706 |
| +100 mil | 1.885 | 2.278 | 1.833 | 1.483 |
| +1 millón | 1.873 | 2.188 | 2.027 | 1.897 |

## Conclusiones

- El volumen creció cerca de 11 veces, pero los tiempos aumentaron solo entre 22 % y 41 %; el tiempo no creció de forma proporcional.
- La consulta de pedidos únicos (`COUNT DISTINCT`) fue la más lenta en los cuatro escenarios.
- Los tiempos se mantuvieron entre 1.43 y 2.77 segundos incluso con más de un millón de registros.
- **Limitación:** una sola medición por consulta y datos sintéticos; para confirmar la escalabilidad se necesitan más repeticiones y control de la caché.

## Recomendaciones

- Repetir cada consulta 3 a 5 veces y reportar la mediana.
- Particionar la tabla Delta por año y mes y ejecutar `OPTIMIZE`.
- Probar con más de 1.2 millones de registros y con la caché controlada.
