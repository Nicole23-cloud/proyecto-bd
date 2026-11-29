¿Cómo responden las consultas cuando crece el volumen de datos?

Evaluación del comportamiento de consultas analíticas en Databricks (Apache Spark + Delta Lake) al incrementar progresivamente el volumen de la tabla de ventas gold_ventas del dataset Olist, de 108,643 a 1,218,643 registros.

Contexto: arquitectura de la solución

La solución Big Data se implementó en Databricks con arquitectura Medallion (Bronze, Silver y Gold) en el notebook 01_Arquitectura_Big_Data_Olist:

Bronze: ingesta de los nueve archivos CSV originales de Olist.
Silver: revisión de nulos y duplicados, limpieza y guardado en formato Delta.
Gold: tabla analítica consolidada de ventas, usada para indicadores de ingresos, pedidos y clientes.

Este experimento parte de la tabla simulacro.olist_personal.gold_ventas (esquema personal), que contenía 108,643 registros. Esa cantidad difiere en 5 registros de la tabla Gold del notebook de arquitectura (108,638).

Pregunta experimental

¿Cómo cambian los tiempos de ejecución de las consultas analíticas y los indicadores de ventas cuando la tabla de ventas pasa de 108,643 a más de un millón de registros?

Objetivo

Evaluar el comportamiento y el rendimiento de la solución Big Data en Databricks ante el incremento progresivo del volumen de datos, mediante la incorporación de registros sintéticos en la tabla de ventas de la capa Gold. Además, analizar la variación de los indicadores principales de ventas y la distribución de los ingresos por categoría de producto, registrando los tiempos de ejecución de las consultas en cada escenario.

Hipótesis

Al incrementar progresivamente el volumen de registros, los tiempos de ejecución de las consultas analíticas podrían aumentar por la mayor cantidad de información procesada. Sin embargo, el procesamiento distribuido de Apache Spark permitiría ejecutar las consultas en tiempos reducidos, incluso al superar el millón de registros.

Archivos
Archivo	Descripción
Explore simulacro.olist_personal.gold_ventas (notebook .ipynb)	Notebook de Databricks con el experimento: consultas, generación de registros sintéticos y salidas
LU_EXPERIMENTO.docx	Informe del experimento: diseño, resultados, análisis, conclusiones, recomendaciones y limitaciones, con las figuras
README.md	Este archivo
Requisitos
Workspace de Databricks con Unity Catalog y entorno Serverless.
Tabla de entrada: simulacro.olist_personal.gold_ventas (108,643 registros).
Permiso para crear tablas en el esquema simulacro.olist_personal.
PySpark y Spark SQL (incluidos en Databricks).
Cómo ejecutar

Ejecutar las celdas del notebook en orden:

Paso	Qué hace
1. Escenario inicial	Consulta gold_ventas: registros, ingresos totales (SUM(price)), pedidos únicos y clientes únicos
2. Copia de trabajo	Crea gold_ventas_experimento con CREATE TABLE ... AS SELECT * para no modificar la tabla original
3. Análisis por categoría	Agrupa por product_category_name (registros, ingresos, precio promedio). El notebook también crea la tabla segmentacion_categorias (segmentación con NTILE) como exploración adicional
4. Etapa 1	Genera 10,000 registros sintéticos con PySpark y los inserta con append (total: 118,643)
5. Etapa 2	Genera 100,000 registros sintéticos y los inserta con append (total: 218,643)
6. Etapa 3	Genera 1,000,000 de registros con crossJoin y los inserta con append (total: 1,218,643)
7. Medición	Después de cada etapa se repiten las mismas consultas y se anota el tiempo que muestra Databricks
8. Gráficos	Tablas pequeñas con los resultados para graficar volumen, ingresos y tiempos por escenario
Metodología

Los registros sintéticos se obtienen de datos existentes: se modifican los identificadores de pedido y cliente (con sufijos _SYN_, _SYN100K_ y _SYN1M_), se aplica una variación aleatoria de ±10 % al precio y se desplaza ligeramente la fecha de compra.

Tipo	Variable / métrica	Definición y unidad
Independiente	Volumen de datos	Registros en la tabla de ventas: 108,643; 118,643; 218,643 y 1,218,643
Dependiente	Tiempo de ejecución	Segundos que tarda cada consulta (ingresos, pedidos, clientes y análisis por categoría), según lo que muestra Databricks
Dependiente	Indicadores de ventas	Ingresos totales (R$), pedidos únicos y clientes únicos de cada escenario
Control	Entorno y consultas	Mismo Databricks Serverless, misma tabla de trabajo y mismas consultas SQL en todos los escenarios

Configuración: Databricks Serverless · Python y SQL · Apache Spark (PySpark) · Delta Lake · dataset Brazilian E-Commerce Public Dataset by Olist · tabla de trabajo simulacro.olist_personal.gold_ventas_experimento.

Resultados obtenidos
Tabla 1. Indicadores según el volumen de datos
Escenario	Registros totales	Ingresos totales (R$)	Pedidos únicos	Clientes únicos
Inicial	108,643	13,045,215.20	95,132	95,127
Incremento de 10 mil	118,643	14,246,834.15	105,132	105,127
Incremento de 100 mil	218,643	26,232,060.14	205,132	205,123
Incremento de 1 millón	1,218,643	146,398,513.38	1,205,132	1,205,078

Los ingresos se calculan con la suma de la columna price, sin incluir los costos de envío.

<img width="602" height="358" alt="image" src="https://github.com/user-attachments/assets/3a9b4b70-3065-4719-a25b-2d76fae6c096" />

Figura 4. Crecimiento del volumen de datos por escenario. 

<img width="602" height="438" alt="image" src="https://github.com/user-attachments/assets/8768290a-7131-4a39-ae8f-e517546089cb" />

Figura 5. Evolución de los ingresos totales por escenario. 

Tabla 2. Tiempos de ejecución de las consultas (segundos)
Escenario	Ingresos (s)	Pedidos (s)	Clientes (s)	Análisis por categoría (s)
Inicial	1.532	1.551	1.527	1.427
Incremento de 10 mil	1.617	2.770	1.512	1.706
Incremento de 100 mil	1.885	2.278	1.833	1.483
Incremento de 1 millón	1.873	2.188	2.027	1.897

Los tiempos del escenario inicial se registraron sobre la tabla gold_ventas original (108,643 registros), antes de crear la tabla de experimento. Los tiempos se mantuvieron entre 1.43 y 2.77 segundos.

<img width="602" height="396" alt="image" src="https://github.com/user-attachments/assets/96179a2c-4daa-45cd-be43-4566e1c4d757" />

Figura 6. Tiempos de ejecución de consultas analíticas según el volumen de datos. 

Análisis por categoría (escenario final)

Las tres categorías con mayores ingresos en el escenario final fueron:

Categoría	Ingresos (R$)

beleza_saude (belleza y salud)	13,919,262.64
relogios_presentes (relojes y regalos)	13,198,501.04
cama_mesa_banho (cama, mesa y baño)	11,473,732.17

Los ingresos, pedidos y clientes aumentan porque los identificadores se modificaron al generar los datos sintéticos; no representan un crecimiento real de transacciones o clientes.

Conclusiones

El experimento permitió evaluar el comportamiento de la solución Big Data ante el crecimiento progresivo de los datos, alcanzando un volumen final de 1,218,643 registros.

Entre el escenario inicial y el final el volumen creció aproximadamente 11 veces, mientras que los tiempos de las consultas aumentaron entre 22 % y 41 % (por ejemplo, ingresos pasó de 1.532 s a 1.873 s y pedidos de 1.551 s a 2.188 s). El tiempo no creció de forma proporcional al volumen.

La consulta de pedidos únicos (COUNT DISTINCT) fue la más lenta en los cuatro escenarios, con un máximo de 2.770 s en el incremento de 10 mil. Esto puede deberse a que contar valores distintos exige más procesamiento que una suma o un conteo simple.

Las consultas registraron tiempos de entre 1.43 y 2.77 segundos; no se observó un aumento proporcional de los tiempos pese al incremento del volumen.

Databricks permitió ejecutar las consultas sobre más de un millón de registros en tiempos reducidos. Para confirmar la escalabilidad sería necesario realizar más repeticiones, controlar la caché y evaluar volúmenes mayores.

Recomendaciones

Repetir las mediciones y usar la mediana: ejecutar cada consulta entre 3 y 5 veces por escenario, descartar la primera ejecución (calentamiento) y reportar mediana y desviación estándar.

Particionar la tabla Delta por año y mes: aplicar particionamiento sobre la fecha de compra y ejecutar OPTIMIZE, para reducir la lectura de datos en consultas filtradas por periodo cuando el volumen siga creciendo.

Evaluar volúmenes mayores con la caché controlada: repetir el experimento con más de 1.2 millones de registros y comparar ejecuciones con y sin caché.

Limitaciones

Datos sintéticos: los registros agregados se generaron a partir de información existente; no representan nuevas transacciones reales.

Identificadores modificados: la generación de identificadores diferenciados incrementó artificialmente los conteos de pedidos y clientes únicos.

Cantidad de mediciones: se registró un tiempo por consulta y escenario; no se calcularon medianas ni desviaciones estándar.

Variación del entorno: los tiempos pueden verse afectados por la caché, la planificación de consultas y los recursos del entorno Serverless.

Alcance del volumen: el experimento llegó a aproximadamente 1.22 millones de registros; no se puede asegurar el mismo comportamiento con volúmenes mucho mayores.

Aleatoriedad sin semilla: los registros sintéticos se generaron con funciones aleatorias sin semilla fija, por lo que una nueva ejecución puede variar los valores de ingresos.

Clientes únicos: el número de clientes únicos no aumentó exactamente en la cantidad de registros agregados; no se determinó la causa de la diferencia.
