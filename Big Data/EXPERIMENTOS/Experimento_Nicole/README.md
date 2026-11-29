# Experimento: ¿importa cómo guardamos los datos?

Comparación de formatos de archivo (**CSV, Parquet, Delta**) y de **particionamiento** (Delta sin particionar vs. particionado por mes) en Databricks, usando la tabla `gold_ventas` del dataset Olist.

## Pregunta experimental

¿Cambia el espacio en disco, el número de archivos, el tiempo de escritura y el tiempo de consulta cuando los mismos datos se almacenan como CSV, Parquet o Delta, y cuando una tabla Delta se particiona por mes frente a no particionarla?

## Objetivo

Determinar, con una medición repetible, cómo influyen el formato de almacenamiento y el particionamiento en el costo (espacio) y el rendimiento (escritura y consulta) de una tabla de ventas.

## Hipótesis

- **H1:** Parquet y Delta ocupan menos espacio y responden más rápido que CSV.
- **H2:** Particionar por mes mejora la consulta de un solo mes.
- **H0:** El formato y el particionamiento no producen diferencias apreciables.

## Archivos

| Archivo | Descripción |
|---|---|
| `03_EXPERIMENTO_FORMATOS_PARTICIONAMIENTO.ipynb` | Cuaderno de Databricks con el experimento |
| `Experimento_Formatos_Particionamiento_4.1.docx` | Informe con la sección 4.1 y las capturas de cada bloque de código |
| `README.md` | Este archivo |

## Requisitos

- Workspace de Databricks con Unity Catalog (catálogo `workspace`).
- Tabla de entrada: `workspace.olist_nuevo.gold_ventas`.
- Permiso para crear el esquema `olist_exp` y un volumen `formatos`.
- Librerías: PySpark y matplotlib (incluidas en Databricks).

## Cómo ejecutar

Ejecutar las celdas en orden:

| Paso | Qué hace |
|---|---|
| 1. Configuración | Define parámetros (`COPIAS = 20`, `REPETICIONES = 3`, `MES_FILTRO = "2017-11"`), crea esquema y volumen, limpia rutas |
| 2. Preparar datos | Multiplica `gold_ventas` por 20 (cambiando `order_id`) y crea `anio_mes`; resultado: 2 172 760 filas |
| 3. Funciones de medición | Tamaño y archivos, mediana de tiempos, lectura por formato y las dos consultas |
| 4. Guardar y medir | Escribe CSV, Parquet, Delta y Delta particionado, y mide cada uno |
| 5. Control | Verifica que los 4 formatos tienen el mismo conteo y la misma suma de `price` |
| 6. Cuadro de resultados | Guarda las métricas en `workspace.olist_exp.resultados_formatos` y calcula razones respecto a CSV |
| 7. Gráficos | Barras de espacio, consulta total y consulta de un mes |

## Metodología

- **Variable independiente:** CSV, Parquet, Delta, Delta_particionado (por `anio_mes`).
- **Métricas:** `tamano_MB`, `archivos`, `escritura_s`, `consulta_todo_s`, `consulta_un_mes_s`.
- **Consultas:** (a) suma de `price` por categoría sobre todas las filas; (b) suma de `price` filtrando el mes 2017-11.
- **Controles:** mismos datos, esquema explícito al leer CSV, un calentamiento por consulta (no cuenta) y 3 repeticiones con la mediana.

## Resultados obtenidos

| Variante | Tamaño (MB) | Archivos | Escritura (s) | Consulta total (s) | Consulta un mes (s) |
|---|---|---|---|---|---|
| CSV | 267.0 | 4 | 6.33 | 1.07 | 1.03 |
| Parquet | 79.5 | 4 | 2.08 | 0.73 | 0.71 |
| Delta | 79.5 | 3 | 2.73 | 0.53 | 0.52 |
| Delta_particionado | 28.1 | 25 | 2.60 | 0.55 | 0.50 |

## Conclusiones

- **H1 se cumple:** Parquet y Delta ocupan 3.4 veces menos que CSV, escriben más rápido y consultan 1.5 y 2.0 veces más rápido.
- **H2 se cumple solo de forma marginal:** la consulta de un mes tarda 0.50 s frente a 0.52 s en Delta sin particionar, una diferencia dentro del ruido de medición. El particionado sí reduce el espacio (28.1 MB) pero genera más archivos (25).
- **Limitación:** una sola corrida con datos multiplicados por 20; con tablas mayores o más corridas el efecto del particionamiento podría ser más claro.
