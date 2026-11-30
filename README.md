# 📊 Proyecto Integrador: Busniness Inteligence y Big Data (Dataset Olist)

Repositorio oficial del proyecto académico enfocado en el diseño de una arquitectura de datos end-to-end utilizando el dataset público de comercio electrónico **Olist**, abarcando desde el modelado relacional y procesamiento distribuido en **Databricks** hasta la visualización analítica en **Power BI**.

---

## 📁 Estructura del Repositorio

En este repositorio encontrará 4 carpetas principales organizadas según las etapas del proyecto:

### 1. `BASE_DE_DATOS/`
Contiene los scripts, modelos y recursos relacionados con el origen y estructuración inicial de los datos:
* Scripts SQL de creación de tablas, esquemas y relaciones.
* Diagramas Entidad-Relación (ER) y diccionario de datos del dataset Olist.
* Archivos base y consultas iniciales de exploración.

### 2. `Big Data/`
Aloja el desarrollo técnico de ingeniería de datos y procesamiento distribuido en **Databricks (Apache Spark / PySpark / Delta Lake)**:
* Notebooks de ingesta, limpieza y transformación siguiendo la **Arquitectura Medallion** (capas *Bronze*, *Silver* y *Gold*).
* Notebooks y documentación de experimentos de escalabilidad y rendimiento (evaluación de tiempos de ejecución con incremento progresivo de registros sintéticos).
* Consultas analíticas en Spark SQL y uso de *Genie Agents*.

### 3. `Business Intelligence/`
Contiene los entregables enfocados en la explotación analítica y toma de decisiones:
* Archivos de proyecto de **Power BI (`.pbix`)** conectados a la capa Gold.
* Dashboards interactivos con indicadores clave de rendimiento (KPIs: ingresos totales, pedidos únicos, clientes y ventas por categoría).
* Documentación del modelo dimensional (modelo estrella) y métricas DAX.

### 4. `Evidencias/`
Recopila el respaldo visual y documental de todo el desarrollo y pruebas realizadas por el equipo:
* Capturas de pantalla de la ejecución de pipelines, clústeres y consultas en Databricks.
* Pruebas de funcionamiento de los tableros en Power BI y validaciones de datos.
* Registros de avance, reuniones y entregables parciales.

---

## 🛠️ Tecnologías Utilizadas
* **Procesamiento Big Data:** Databricks, Apache Spark (PySpark / Spark SQL), Delta Lake.
* **Visualización y BI:** Microsoft Power BI.
* **Control de Versiones:** Git & GitHub.

---
