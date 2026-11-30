# Limpieza y validación del dataset Olist x10 (PySpark + Databricks)

Pipeline de calidad de datos y modelado analítico sobre el dataset de comercio electrónico **Olist** (versión ampliada "x10", cerca de un millón de pedidos). El proyecto diagnostica seis tablas crudas, las limpia, las publica como tablas Delta en Databricks y construye una tabla analítica final (`gold_ventas`) con un registro por ítem de pedido. Al final se valida el resultado frente a la versión original del dataset.

![Figura 3. Ingresos totales por estado del cliente, 2017 vs 2018](docs/img/figura3_ingresos_estado.png)

## Tabla de contenidos

1. [Objetivo](#objetivo)
2. [Datos de entrada](#datos-de-entrada)
3. [Requisitos](#requisitos)
4. [Cómo reproducirlo](#cómo-reproducirlo)
5. [Reglas de limpieza](#reglas-de-limpieza)
6. [Resultados principales](#resultados-principales)
7. [Limitaciones](#limitaciones)
8. [Estructura del repositorio](#estructura-del-repositorio)
9. [Autor](#autor)

## Objetivo

Construir un proceso reproducible que transforme seis archivos CSV crudos en un modelo de datos limpio y listo para análisis, y comprobar que el resultado es consistente con la versión original del dataset.

Objetivos específicos:

1. Diagnosticar la calidad de las tablas: nulos, vacíos, duplicados, registros mal formados y valores inválidos.
2. Aplicar reglas de limpieza justificadas (normalización, imputación, validación de dominios e integridad referencial) sin perder datos de forma silenciosa.
3. Publicar las tablas limpias y la tabla `gold_ventas`.
4. Verificar la tabla final con consultas analíticas y pruebas SQL, y compararla con `olist_nuevo.gold_ventas`.

## Datos de entrada

El proyecto usa seis archivos CSV del dataset público [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), en su versión ampliada "x10". **Los archivos no se incluyen en este repositorio** por su tamaño.

| Tabla | Archivo | Filas | Columnas |
|---|---|---|---|
| Categorías | `olist_category_name_translation_dataset_x10.csv` | 710 | 2 |
| Clientes | `olist_customers_dataset_x10.csv` | 994,410 | 5 |
| Ítems de pedido | `olist_order_items_dataset_x10.csv` | 1,126,500 | 7 |
| Pedidos | `olist_orders_dataset_x10.csv` | 994,410 | 8 |
| Productos | `olist_products_dataset_x10.csv` | 329,510 | 9 |
| Vendedores | `olist_sellers_dataset_x10.csv` | 30,963 | 4 |

## Requisitos

- Databricks (el notebook usa `spark`, `display()`, `%sql` y Unity Catalog).
- Cómputo con Apache Spark (PySpark).
- Permisos para leer el volumen de entrada y crear esquemas y tablas en el catálogo `workspace`.
- Para las celdas finales de comparación: el esquema `workspace.olist_nuevo` con la tabla `gold_ventas` de la versión original (columnas en inglés). **No se crea en este notebook.**

Variable a ajustar en la primera celda según tu entorno:

```python
ruta = "/Volumes/workspace/bdrodriguez/unidad_r/SemFinal/"
```

## Cómo reproducirlo

1. Sube los seis CSV al volumen de Databricks y actualiza la variable `ruta`.
2. Importa `notebooks/NRodriguez.ipynb` en tu workspace.
3. Ejecuta las celdas **de arriba hacia abajo**, sin saltarte ninguna:

| Fase | Contenido | Punto de control |
|---|---|---|
| 1. Carga y exploración | Lectura de los seis CSV, filas, columnas y esquema | Seis DataFrames cargados |
| 2. Diagnóstico | Nulos, vacíos, duplicados, vendedores sospechosos, líneas con campos de más o de menos | Anomalías identificadas |
| 3. Limpieza | Vendedores, productos, clientes, pedidos, ítems e integridad referencial | Tabla `resumen` antes/después |
| 4. Persistencia | Esquema `olist_limpioro` y tablas `tb_*` | Cinco tablas listadas |
| 5. Tabla Gold | `gold_ventas` (39 columnas, grano de ítem) | Filas = ítems, sin duplicados |
| 6. Evaluación | Consultas analíticas, Test 2, Test 4 y comparación con `olist_nuevo` | Resultados coherentes |

> Consejo: en Databricks, una celda `%sql` con varias sentencias muestra solo el resultado de la última. Si quieres ver ambas consultas de los Test 2 y Test 4, ejecútalas en celdas separadas.

## Reglas de limpieza

| Elemento | Regla |
|---|---|
| Vendedores | Relectura con `multiLine`, normalización de texto, código postal a 5 dígitos, recorte de ciudades con texto adicional, relleno de ciudad por la más frecuente de su código postal, validación de estado y deduplicación por `seller_id` |
| Productos | Corrección de columnas con error ortográfico (`lenght` a `length`), peso y medidas menores o iguales a 0 pasan a nulo, bandera `sin_info_producto`, imputación por mediana (peso 700 g, largo 26 cm, alto 14 cm, ancho 20 cm) y traducción de categorías |
| Clientes | Validación de estado (27 UF) y ciudad, código postal a 5 dígitos |
| Pedidos | Conversión de fechas, estados válidos, anulación de entregas anteriores a la compra, variables `anio`, `mes`, `dias_entrega` y `entrega_tardia` |
| Ítems | Precio mayor que 0, flete mayor o igual a 0, `total_item`, y marcado de atípicos por IQR (límite 281.68). **Se marcan, no se eliminan** |
| Integridad referencial | Solo se conservan ítems con pedido, producto y vendedor existentes |

## Resultados principales

### Efecto de la limpieza

| Tabla | Filas antes | Filas después | Removidas |
|---|---|---|---|
| Clientes | 994,410 | 994,410 | 0 |
| Vendedores | 30,963 | 30,950 | 13 |
| Productos | 329,510 | 329,510 | 0 |
| Pedidos | 994,410 | 994,410 | 0 |
| Ítems | 1,126,500 | 1,126,500 | 0 |

- Las 13 filas "removidas" de vendedores corresponden a registros partidos por un salto de línea dentro del campo ciudad, que se recuperan al leer con `multiLine`. La cuarentena quedó en 0.
- 610 productos sin atributos descriptivos quedaron marcados con `sin_info_producto = true`.
- 84,424 ítems (7.49 %) se marcaron como precios atípicos.

### Tabla `gold_ventas`

| Verificación | Resultado |
|---|---|
| Filas | 1,126,500 (igual a ítems de origen) |
| Duplicados por (`id_pedido`, `num_item`) | 0 |
| Columnas | 39 |
| Pedidos únicos | 986,660 |
| Clientes únicos | 954,200 |
| Vendedores únicos | 30,950 |

### Comparación con la versión original

| Métrica | olist_limpioro (x10) | olist_nuevo (original) |
|---|---|---|
| Registros | 1,126,500 | 108,638 |
| Pedidos únicos | 986,660 | 95,127 |
| Ítems por pedido | 1.14 | 1.14 |
| Pedidos por cliente | 1.03 | 1.03 |
| Ticket promedio | 164.19 | 159.96 |

La versión x10 conserva la estructura de la original: razones de escala cercanas a 10 y proporciones idénticas de ítems por pedido y pedidos por cliente.

### Figuras

![Figura 1. Resultado del Test 4: ranking con ROW_NUMBER](docs/img/figura1_test4_ranking.png)

![Figura 2. Resultado del Test 2: GROUP BY por estado y año](docs/img/figura2_test2_groupby.png)

![Figura 3. Ingresos totales por estado del cliente, 2017 vs 2018](docs/img/figura3_ingresos_estado.png)

![Figura 4. Total de registros: olist_limpioro vs olist_nuevo](docs/img/figura4_total_registros.png)

> Las Figuras 1 y 2 corresponden a resultados sobre `olist_nuevo.gold_ventas`.

## Limitaciones

- **Los datos x10 son una replicación, no datos nuevos.** Las categorías aparecen como `health_beauty_x1` a `health_beauty_x9`, por lo que el top 10 por ingresos está formado por copias de una misma categoría. Habría que consolidar el sufijo `_xN` antes de analizar categorías.
- **Fechas posiblemente desplazadas.** La serie llega hasta 2019, mientras que el dataset original abarca hasta 2018. Las tendencias temporales pueden ser un efecto de la replicación.
- **Comparación no estrictamente equivalente.** La construcción de `olist_nuevo.gold_ventas` no se muestra en el notebook.
- **Pruebas de rendimiento limitadas.** Una sola ejecución por prueba, sin control de caché ni documentación del clúster. Los tiempos guardados incluyen ambas consultas de cada celda, por lo que no permiten comparar el rendimiento entre esquemas.
- **Reglas de validación sin casos reales.** Cuarentena de vendedores, rechazo de clientes, estados inválidos y entregas incoherentes dieron 0 casos.
- **Imputación simple.** Las medidas de 610 productos se completaron con medianas globales aproximadas (`approxQuantile`).
- **Alcance.** No se incluyen las tablas de pagos, reseñas ni geolocalización, y el notebook no indica la moneda.
- **Reproducibilidad.** No se guardó la versión del runtime y `approxQuantile` puede variar levemente entre ejecuciones.

## Estructura del repositorio

```
.
├── README.md
├── notebooks/
│   └── NRodriguez.ipynb
├── docs/
│   ├── Informe_del_experimento_Olist_x10_con_figuras.docx
│   └── img/
│       ├── figura1_test4_ranking.png
│       ├── figura2_test2_groupby.png
│       ├── figura3_ingresos_estado.png
│       └── figura4_total_registros.png
└── .gitignore
```

## Autor

**N. Rodríguez** — Proyecto de Big Data / Ingeniería de datos.

Dataset original: [Olist en Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (licencia CC BY-NC-SA 4.0).
