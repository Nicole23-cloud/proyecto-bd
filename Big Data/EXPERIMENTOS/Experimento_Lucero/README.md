1. ARQUITECTURA E IMPLEMENTACIÓN DE LA SOLUCIÓN EN DATABRICKS
La solución fue implementada en Databricks mediante una arquitectura de datos basada en el modelo Medallion, que organiza el procesamiento en tres capas: Bronze, Silver y Gold. Para ello, se utilizó el notebook 01_Arquitectura_Big_Data_Olist, encargado de la carga, limpieza, transformación y preparación de los datos del conjunto de datos Olist.
En la capa Bronze, se realizó la ingesta de los nueve archivos CSV del conjunto de datos Olist, conservando la información original como fuente del procesamiento.
<img width="573" height="420" alt="image" src="https://github.com/user-attachments/assets/ac8d6c8e-5068-4ba1-a3ff-85f1a072b0b0" />

Figura 1. Ingesta y extracción de archivos originales Olist en la capa Bronze. 

Posteriormente, en la capa Silver, se efectuó la revisión de la calidad de los datos, identificando valores nulos y registros duplicados. También se aplicaron procesos de limpieza, estandarización y transformación para organizar la información y facilitar su análisis.

