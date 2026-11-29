1. ARQUITECTURA E IMPLEMENTACIÓN DE LA SOLUCIÓN EN DATABRICKS
   
La solución fue implementada en Databricks mediante una arquitectura de datos basada en el modelo Medallion, que organiza el procesamiento en tres capas: Bronze, Silver y Gold. Para ello, se utilizó el notebook 01_Arquitectura_Big_Data_Olist, encargado de la carga, limpieza, transformación y preparación de los datos del conjunto de datos Olist.

En la capa Bronze, se realizó la ingesta de los nueve archivos CSV del conjunto de datos Olist, conservando la información original como fuente del procesamiento.

<img width="573" height="420" alt="image" src="https://github.com/user-attachments/assets/ac8d6c8e-5068-4ba1-a3ff-85f1a072b0b0" />

Figura 1. Ingesta y extracción de archivos originales Olist en la capa Bronze. 

Posteriormente, en la capa Silver, se efectuó la revisión de la calidad de los datos, identificando valores nulos y registros duplicados. También se aplicaron procesos de limpieza, estandarización y transformación para organizar la información y facilitar su análisis.

<img width="611" height="590" alt="image" src="https://github.com/user-attachments/assets/590eeb84-91ac-47ee-a322-66333e5d38aa" />

<img width="598" height="751" alt="image" src="https://github.com/user-attachments/assets/52bcd9d6-ede3-4ae7-9955-e294cc67768c" />

<img width="601" height="401" alt="image" src="https://github.com/user-attachments/assets/6f14091a-c2b3-4ea6-8947-1d5c2dc1517b" />

<img width="602" height="379" alt="image" src="https://github.com/user-attachments/assets/556fd46a-dbcc-43b1-81ec-f65de8b2f4d5" />

Figura 2. Limpieza, validación de duplicados y guardado en formato Delta en la capa Silver. 

Finalmente, en la capa Gold, se prepararon las estructuras de datos orientadas al análisis del negocio, incluyendo información relacionada con clientes, productos, vendedores, pedidos y ventas. Esta capa permite obtener información consolidada y desarrollar indicadores sobre ingresos, pedidos y comportamiento de las ventas.

<img width="608" height="631" alt="image" src="https://github.com/user-attachments/assets/462acb44-64e8-4de6-bc33-eaea3df1e9a1" />













