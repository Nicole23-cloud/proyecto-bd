1. ARQUITECTURA E IMPLEMENTACIÓN DE LA SOLUCIÓN EN DATABRICKS
La solución fue implementada en Databricks mediante una arquitectura de datos basada en el modelo Medallion, que organiza el procesamiento en tres capas: Bronze, Silver y Gold. Para ello, se utilizó el notebook 01_Arquitectura_Big_Data_Olist, encargado de la carga, limpieza, transformación y preparación de los datos del conjunto de datos Olist.
En la capa Bronze, se realizó la ingesta de los nueve archivos CSV del conjunto de datos Olist, conservando la información original como fuente del procesamiento.

Figura 1. Ingesta y extracción de archivos originales Olist en la capa Bronze. 
Posteriormente, en la capa Silver, se efectuó la revisión de la calidad de los datos, identificando valores nulos y registros duplicados. También se aplicaron procesos de limpieza, estandarización y transformación para organizar la información y facilitar su análisis.




Figura 2. Limpieza, validación de duplicados y guardado en formato Delta en la capa Silver. 

Finalmente, en la capa Gold, se prepararon las estructuras de datos orientadas al análisis del negocio, incluyendo información relacionada con clientes, productos, vendedores, pedidos y ventas. Esta capa permite obtener información consolidada y desarrollar indicadores sobre ingresos, pedidos y comportamiento de las ventas.


Figura 3. Construcción y validación de la tabla analítica consolidada en la capa Gold. 
El procesamiento se realizó utilizando Apache Spark y PySpark para las transformaciones de datos, y SQL para las consultas analíticas. De esta manera, Databricks permitió centralizar el flujo de procesamiento y disponer de información estructurada para las visualizaciones y experimentaciones posteriores.
2. EXPERIMENTACIÓN – SOLUCIÓN BIG DATA (DATABRICKS) 
Experimento: evaluación del comportamiento de las consultas analíticas ante el incremento progresivo del volumen de datos en la tabla de ventas de la capa Gold.
2.1. Objetivo del experimento
Evaluar el comportamiento y el rendimiento de la solución de Big Data implementada en Databricks ante el incremento progresivo del volumen de datos, mediante la incorporación de registros sintéticos en la tabla de ventas de la capa Gold. Asimismo, analizar la variación de los indicadores principales de ventas y la distribución de los ingresos por categoría de producto, registrando los tiempos de ejecución de las consultas analíticas en cada escenario.
Hipótesis: Al incrementar progresivamente el volumen de registros, los tiempos de ejecución de las consultas analíticas podrían aumentar debido a la mayor cantidad de información procesada. Sin embargo, el procesamiento distribuido de Apache Spark permitiría ejecutar las consultas en tiempos reducidos, incluso al superar el millón de registros.
2.2. Procedimiento
El experimento se desarrolló en Databricks utilizando como punto de partida la tabla simulacro.olist_personal.gold_ventas, perteneciente al esquema personal simulacro.olist_personal, que contenía inicialmente 108,643 registros. Esta cantidad difiere en 5 registros de la tabla Gold del notebook de arquitectura (108,638). Para evitar modificar la información original, se creó una copia de trabajo denominada gold_ventas_experimento. 
La metodología consistió en incrementar progresivamente el volumen de información mediante la generación e inserción de registros sintéticos utilizando PySpark. Estos registros se obtuvieron a partir de datos existentes, modificando los identificadores de pedidos y clientes para generar valores diferenciados, aplicando variaciones aleatorias de ±10 % en los precios y desplazando ligeramente las fechas de compra.
El procedimiento se desarrolló en tres etapas:
Etapa 1: Incremento de 10,000 registros.
Se seleccionaron 10,000 registros de la tabla de trabajo y se generaron registros sintéticos mediante PySpark. Posteriormente, se incorporaron a la tabla mediante una operación de escritura en modo append, alcanzando un total de 118,643 registros.
Etapa 2: Incremento de 100,000 registros.
Se realizó una segunda generación de 100,000 registros sintéticos a partir de la información disponible en la tabla de trabajo. Los nuevos registros se incorporaron de manera acumulativa, obteniendo un volumen total de 218,643 registros.
Etapa 3: Incremento de 1,000,000 de registros.
Finalmente, se generó un millón de registros sintéticos mediante operaciones de replicación con crossJoin y transformaciones en PySpark. Los registros fueron agregados a la tabla existente, alcanzando un volumen final de 1,218,643 registros.
Después de cada incremento se verificó la cantidad de registros y se ejecutaron consultas SQL para calcular los siguientes indicadores:
Ingresos totales, mediante la suma de la columna price.
Pedidos únicos, mediante el conteo de identificadores distintos de pedidos.
Clientes únicos, mediante el conteo de identificadores distintos de clientes.
Análisis de ingresos por categoría de producto, mediante agrupaciones y funciones de agregación.
Finalmente, se registraron los tiempos de ejecución mostrados por Databricks para evaluar el comportamiento de las consultas ante los diferentes volúmenes de información.
2.3. Configuración y condiciones de prueba

Elemento
Descripción
Plataforma
Databricks
Entorno de procesamiento
Serverless
Lenguaje
Python y SQL
Motor de procesamiento
Apache Spark
Interfaz de procesamiento
PySpark
Almacenamiento
Delta Lake
Dataset
Brazilian E-Commerce Public Dataset by Olist
Tabla de trabajo
simulacro.olist_personal.gold_ventas_experimento
Volumen inicial
108,643 registros
Volúmenes adicionales
10,000; 100,000 y 1,000,000 registros
Volumen final
1,218,643 registros
Tipo de datos agregados
Registros sintéticos derivados de los datos originales

   Variables y métricas del experimento. 

Tipo
Variable / métrica
Definición y unidad
Independiente
Volumen de datos
Cantidad de registros en la tabla de ventas: 108,643; 118,643; 218,643 y 1,218,643
Dependiente
Tiempo de ejecución
Segundos que tarda cada consulta (ingresos, pedidos, clientes y análisis por categoría), según lo que muestra Databricks
Dependiente
Indicadores de ventas
Ingresos totales (R$), pedidos únicos y clientes únicos de cada escenario
Control
Entorno y consultas
Mismo Databricks Serverless, misma tabla de trabajo y mismas consultas SQL en todos los escenarios


2.4. Resultados del experimento
Los resultados obtenidos durante las tres etapas de incremento se presentan en la siguiente tabla comparativa:
Tabla 1. Comparación de indicadores según el volumen de datos
Escenario
Registros totales
Ingresos totales (R$ )
Pedidos únicos
Clientes únicos
Inicial
108,643
13,045,215.20
95,132
95,127
Incremento de 10 mil
118,643
14,246,834.15
105,132
105,127
Incremento de 100 mil
218,643
26,232,060.14
205,132
205,123
Incremento de 1 millón
1,218,643
146,398,513.38
1,205,132
1,205,078

Fuente: Elaboración propia a partir de los resultados obtenidos en Databricks.
Los resultados muestran un crecimiento progresivo de los indicadores conforme se incorporaron los registros sintéticos. En el escenario final se alcanzaron 1,218,643 registros y unos ingresos acumulados de R$ 146,398,513.38, calculados a partir de la suma de la columna price, sin incluir los costos de envío.

Figura 4. Crecimiento del volumen de datos por escenario. 

Figura 5. Evolución de los ingresos totales por escenario. 
Tabla 2. Tiempos de ejecución de las consultas analíticas
Escenario
Ingresos (s)
Pedidos (s)
Clientes (s)
Análisis por categoría (s)
Inicial
1.532
1.551
1.527
1.427
Incremento de 10 mil
1.617
2.770
1.512
1.706
Incremento de 100 mil
1.885
2.278
1.833
1.483
Incremento de 1 millón
1.873
2.188
2.027
1.897

Fuente: Elaboración propia a partir de los tiempos registrados en Databricks.
Se observa que los tiempos de ejecución se mantuvieron dentro de un intervalo aproximado de 1.43 a 2.77 segundos en las mediciones disponibles. Aunque el volumen de datos aumentó considerablemente, las consultas no presentaron un incremento proporcional en sus tiempos de ejecución.

Figura 6. Tiempos de ejecución de consultas analíticas según el volumen de datos. 
2.5. Análisis de resultados
Efecto del incremento del volumen. El experimento permitió comprobar que la tabla de ventas pudo ampliarse progresivamente desde 108,643 hasta 1,218,643 registros. Este crecimiento permitió evaluar las consultas analíticas en diferentes escenarios de carga y observar la capacidad de procesamiento de Databricks frente a un volumen superior al millón de registros.
Comportamiento de los indicadores. Los ingresos totales aumentaron conforme se incorporaron nuevos registros sintéticos. Asimismo, se incrementaron los conteos de pedidos y clientes únicos. Este comportamiento responde a la modificación de los identificadores durante la generación de los datos sintéticos, por lo que no representa un crecimiento real de transacciones o clientes.
Análisis por categoría. La agrupación de los registros por categoría permitió identificar las categorías con mayores ingresos en el escenario final. Los primeros lugares correspondieron a belleza y salud (beleza_saude), relojes y regalos (relogios_presentes) y cama, mesa y baño (cama_mesa_banho), con ingresos de R$ 13,919,262.64, R$ 13,198,501.04 y R$ 11,473,732.17, respectivamente.
Comportamiento del rendimiento. Los tiempos registrados no aumentaron de forma proporcional al crecimiento del volumen de información. Esto puede relacionarse con el procesamiento distribuido de Apache Spark, la planificación de consultas y el uso de mecanismos de optimización y caché de Databricks. Sin embargo, debido a que se registró una medición por consulta y escenario, los resultados representan observaciones puntuales y no una comparación estadística definitiva.
2.6. Conclusiones:
El experimento permitió evaluar el comportamiento de la solución Big Data ante el crecimiento progresivo de los datos, alcanzando un volumen final de 1,218,643 registros mediante la incorporación de información sintética.
Entre el escenario inicial y el final, el volumen creció aproximadamente 11 veces (de 108,643 a 1,218,643 registros), mientras que los tiempos de las consultas aumentaron entre 22 % y 41 % (por ejemplo, ingresos pasó de 1.532 s a 1.873 s y pedidos de 1.551 s a 2.188 s). Esto evidencia que el tiempo no creció de forma proporcional al volumen.
La consulta de pedidos únicos (COUNT DISTINCT) fue la más lenta en los cuatro escenarios, con un máximo de 2.770 s en el incremento de 10 mil. Esto puede deberse a que contar valores distintos exige más procesamiento que una suma o un conteo simple.
En cuanto al rendimiento, las consultas registraron tiempos aproximados de entre 1.43 y 2.77 segundos en las mediciones disponibles. A pesar del incremento del volumen de datos, no se observó un aumento proporcional de los tiempos de ejecución, lo que evidencia un comportamiento favorable del procesamiento en el entorno evaluado de Databricks.
Finalmente, se concluye que Databricks permitió ejecutar las consultas analíticas sobre un volumen superior al millón de registros en tiempos reducidos. No obstante, para confirmar la escalabilidad y estabilidad del rendimiento sería necesario realizar más repeticiones, controlar las condiciones de caché y evaluar volúmenes adicionales.
2.7. Recomendaciones:
Repetir las mediciones y usar la mediana: ejecutar cada consulta entre 3 y 5 veces por escenario, descartar la primera ejecución (calentamiento) y reportar mediana y desviación estándar, para que la comparación de tiempos sea estadísticamente más confiable.
Particionar la tabla Delta por año y mes: aplicar particionamiento sobre la fecha de compra y ejecutar OPTIMIZE, para reducir la lectura de datos en consultas filtradas por periodo cuando el volumen siga creciendo.
Evaluar volúmenes mayores con la caché controlada: repetir el experimento con volúmenes superiores a 1.2 millones de registros y comparar ejecuciones con y sin caché, para confirmar si el tiempo se mantiene estable.
2.8. Limitaciones del experimento
Uso de datos sintéticos: Los registros agregados se generaron a partir de información existente, por lo que conservan características de la distribución original. En consecuencia, los resultados no representan nuevas transacciones reales.
Identificadores modificados: La generación de identificadores diferenciados incrementó artificialmente los conteos de pedidos y clientes únicos.
Cantidad de mediciones: Se registró un tiempo de ejecución por consulta y escenario, por lo que no se calcularon medianas ni desviaciones estándar.
Variación del entorno: Los tiempos pueden verse afectados por la caché, la planificación de consultas y los recursos disponibles en el entorno Serverless.
Alcance del volumen: El experimento alcanzó aproximadamente 1.22 millones de registros; por ello, no se puede asegurar el mismo comportamiento ante volúmenes considerablemente mayores.
Aleatoriedad sin semilla: Los registros sintéticos se generaron con funciones aleatorias sin semilla fija, por lo que una nueva ejecución puede variar los valores de ingresos.
Clientes únicos: El número de clientes únicos no aumentó exactamente en la cantidad de registros agregados; no se determinó la causa de la diferencia.

