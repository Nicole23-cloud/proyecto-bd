# Experimento: ¿cómo cambia el rendimiento al multiplicar por 10 el volumen de datos?

Pruebas de rendimiento de consultas SQL en Databricks sobre la tabla `gold_ventas` del conjunto de datos Olist, comparando una versión ampliada diez veces (x10) con la versión original.

![Figura 3. Ingresos totales por estado del cliente, 2017 vs 2018](docs/img/figura3_ingresos_estado.png)

## Pregunta experimental

¿Siguen respondiendo en un tiempo razonable las consultas con funciones de ventana y agregaciones cuando el volumen de datos aumenta unas 10 veces, y se mantiene la estructura de los datos frente a la versión original?

## Objetivo

Determinar cómo influye el aumento de volumen (de 108,638 a 1,126,500 registros) en el rendimiento de las consultas y en la estructura de una tabla de ventas, después de limpiar y modelar los datos para que la medición sea confiable.

## Hipótesis

- **H1**: Las consultas con función de ventana y con agregación responden en pocos segundos aun con 10 veces más datos.
- **H2**: La versión x10 conserva la estructura de la original (ítems por pedido, pedidos por cliente y ticket promedio).
- **H0**: El aumento de volumen vuelve las consultas poco prácticas o altera la estructura de los datos.

## Archivos

| Archivo | Descripción |
|---|---|
| `notebooks/NRodriguez.ipynb` | Cuaderno de Databricks con la limpieza, el modelado y el experimento |
| `docs/Informe_del_experimento_Olist_x10_con_figuras.docx` | Informe con objetivo, procedimiento, configuración, resultados, conclusiones, limitaciones y las capturas |
| `docs/img/` | Capturas de las pruebas (Figuras 1 a 4) |
| `.gitignore` | Excluye los CSV y archivos temporales |
| `README.md` | Este archivo |

## Requisitos

- Databricks con Apache Spark (PySpark) y Unity Catalog.
- Permisos para leer el volumen de entrada y crear esquemas y tablas en el catálogo `workspace`.
- Los seis CSV del dataset [Olist en Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), versión x10, en el volumen `/Volumes/workspace/bdrodriguez/unidad_r/SemFinal/` (los archivos no se incluyen en este repositorio por su tamaño).
- Para las pruebas de comparación: el esquema `workspace.olist_nuevo` con la tabla `gold_ventas` de la versión original (columnas en inglés). No se crea en este notebook.

## Cómo ejecutar

Ejecutar las celdas en orden, de arriba hacia abajo:

| Paso | Qué hace |
|---|---|
| 1. Carga | Define `ruta` y lee los seis CSV (categorías, clientes, ítems, pedidos, productos y vendedores) |
| 2. Diagnóstico | Cuenta filas, nulos, vacíos y duplicados; revisa vendedores sospechosos y líneas con campos de más o de menos |
| 3. Limpieza | Normaliza texto, imputa productos por mediana, valida estados y fechas, marca precios atípicos (IQR, límite 281.68) y verifica integridad referencial |
| 4. Guardar tablas limpias | Crea el esquema `olist_limpioro` y guarda las tablas `tb_clientes`, `tb_vendedores`, `tb_productos`, `tb_pedidos` y `tb_items` |
| 5. Tabla Gold | Une las tablas en `gold_ventas` (1,126,500 filas, 39 columnas, un registro por ítem de pedido) |
| 6. Control | Verifica que las filas de `gold_ventas` igualen a los ítems y que no haya duplicados por (`id_pedido`, `num_item`) |
| 7. Consultas analíticas | Ingresos por mes, categorías con más ingresos y entregas por estado |
| 8. Pruebas de rendimiento | Ejecuta Test 4 (ventana), Test 2 (agregación) y la comparación de volumen con `olist_nuevo` |

## Metodología

- **Variable independiente:** versión del conjunto de datos (`olist_limpioro.gold_ventas`, x10, frente a `olist_nuevo.gold_ventas`, original).
- **Métricas:** tiempo de ejecución de la celda, registros, pedidos únicos, clientes únicos, vendedores únicos, ingresos totales, ítems por pedido, pedidos por cliente y ticket promedio.
- **Consultas:** (a) Test 4: ranking de los 10 mayores montos por estado del cliente en 2018 con `ROW_NUMBER() OVER (PARTITION BY ...)`; (b) Test 2: pedidos, ingresos totales y precio promedio por estado del cliente y año con `GROUP BY` (top 20); (c) comparación de volumen y estructura con dos CTE y `UNION ALL`.
- **Controles:** limpieza previa con la misma lógica, verificación de que no hay duplicados ni registros huérfanos, y comparación de proporciones estructurales entre versiones. No se hicieron repeticiones ni control de caché (ver Conclusiones).

## Resultados obtenidos

### Tiempos de las pruebas

| Prueba | Qué mide | Tiempo | Filas del resultado |
|---|---|---|---|
| Test 4: Window Functions | Función de ventana | 2.301 s | 270 |
| Test 2: GROUP BY | Agregación | 2.793 s | 20 |
| Comparación de volumen y estructura | Dos CTE con `UNION ALL` | 3.5 s | 2 |

### Volumen y estructura

| Métrica | olist_limpioro (x10) | olist_nuevo (original) |
|---|---|---|
| Registros | 1,126,500 | 108,638 |
| Pedidos únicos | 986,660 | 95,127 |
| Clientes únicos | 954,200 | 92,079 |
| Vendedores únicos | 30,950 | 2,912 |
| Ingresos totales | 161,998,137 | 15,216,420 |
| Ítems por pedido | 1.14 | 1.14 |
| Pedidos por cliente | 1.03 | 1.03 |
| Ticket promedio | 164.19 | 159.96 |

### Control de calidad de la tabla Gold

| Verificación | Resultado |
|---|---|
| Filas de `gold_ventas` frente a ítems de origen | 1,126,500 = 1,126,500 |
| Duplicados por (`id_pedido`, `num_item`) | 0 |
| Columnas | 39 |
| Vendedores rechazados en cuarentena | 0 |
| Ítems con precio atípico (marcados, no eliminados) | 84,424 (7.49 %) |

### Capturas

**Test 4: función de ventana (ranking por estado)**

![Figura 1. Resultado del Test 4: ranking con ROW_NUMBER (270 filas, 2.301 s)](docs/img/figura1_test4_ranking.png)

**Test 2: agregación con GROUP BY**

![Figura 2. Resultado del Test 2: GROUP BY por estado y año (20 filas, 2.793 s)](docs/img/figura2_test2_groupby.png)

![Figura 3. Ingresos totales por estado del cliente, 2017 vs 2018](docs/img/figura3_ingresos_estado.png)

**Comparación de volumen entre versiones**

![Figura 4. Total de registros: olist_limpioro (1,126,500) vs olist_nuevo (108,638)](docs/img/figura4_total_registros.png)

> Las Figuras 1 y 2 muestran los resultados de `olist_nuevo`: cada celda contiene dos consultas (una por esquema) y Databricks muestra solo el resultado de la última.

## Conclusiones

- **H1 se cumple:** las tres consultas se ejecutaron en 2.3 a 3.5 s sobre 1,126,500 filas, unas 10.4 veces más que la versión original.
- **H2 se cumple:** la estructura se conserva idéntica (1.14 ítems por pedido y 1.03 pedidos por cliente) y el ticket promedio difiere solo 2.6 % (164.19 frente a 159.96).
- **No se puede cuantificar la diferencia de rendimiento entre versiones:** los resultados guardados de los Test 2 y 4 corresponden solo a `olist_nuevo`, y cada tiempo cubre las dos consultas de la celda. Para medirlo, hay que ejecutar cada consulta en una celda separada.
- **Limitación:** una sola corrida por prueba, sin repeticiones, sin control de caché y sin documentar el tamaño del clúster; los tiempos son orientativos. Además, los datos x10 son una replicación: las categorías aparecen como `health_beauty_x1` a `health_beauty_x9` y la serie llega hasta 2019 (el original abarca hasta 2018), por lo que las tendencias por categoría y por fecha no son datos independientes.

## Autor

**N. Rodríguez**

Dataset original: [Olist en Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
