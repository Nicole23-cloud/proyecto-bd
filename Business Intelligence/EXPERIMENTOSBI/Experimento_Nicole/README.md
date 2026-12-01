# Experimento de concurrencia en SQL Server con Python

## Descripción del proyecto

Este proyecto evalúa el rendimiento de SQL Server cuando varios usuarios ejecutan consultas simultáneamente sobre una misma tabla. Para ello, se utiliza Python con la librería `pyodbc`, que permite establecer conexiones con SQL Server y ejecutar consultas desde diferentes tareas concurrentes.

El experimento busca observar cómo varían los tiempos de respuesta cuando aumenta la cantidad de usuarios que realizan consultas al mismo tiempo.

## Objetivo

Evaluar el comportamiento y los tiempos de respuesta de SQL Server ante diferentes niveles de concurrencia, simulando 1, 5 y 10 usuarios.

## Tecnologías utilizadas

- Python 3.14
- SQL Server
- ODBC Driver 18 for SQL Server
- PyODBC
- ThreadPoolExecutor
- Base de datos: `DATAMART_OLIST`

## Consulta ejecutada

Se utilizó la siguiente consulta para obtener la cantidad de registros de la tabla de ventas:

```sql
SELECT COUNT_BIG(*)
FROM dbo.fact_ventas;
```

La consulta devuelve un total de 108638 registros.

## Metodología del experimento

Se realizaron pruebas con tres escenarios:

- **1 usuario:** ejecuta una consulta por ronda.
- **5 usuarios:** ejecutan cinco consultas concurrentemente por ronda.
- **10 usuarios:** ejecutan diez consultas concurrentemente por ronda.

Cada escenario se repitió durante cinco rondas. Antes de iniciar las mediciones se ejecutó una consulta de calentamiento, cuyo resultado no fue incluido en los cálculos.

En total se realizaron 80 consultas:

| Usuarios | Rondas | Consultas por ronda | Total de consultas |
|---|---:|---:|---:|
| 1 | 5 | 1 | 5 |
| 5 | 5 | 5 | 25 |
| 10 | 5 | 10 | 50 |
| **Total** | | | **80** |

## Indicadores evaluados

- **Tiempo promedio:** promedio de los tiempos individuales de ejecución de las consultas.
- **Tiempo mínimo:** menor tiempo individual registrado.
- **Tiempo máximo:** mayor tiempo individual registrado.
- **Mediana:** valor central de los tiempos individuales ordenados.
- **Consultas exitosas:** cantidad de consultas que finalizaron correctamente.
- **Tiempo total del grupo:** tiempo transcurrido desde el inicio de las tareas concurrentes hasta que todas finalizaron en una ronda.

## Resultados obtenidos

| Indicador | 1 usuario | 5 usuarios | 10 usuarios |
|---|---:|---:|---:|
| Consultas realizadas | 5 | 25 | 50 |
| Tiempo promedio (ms) | 10.390 | 13.098 | 14.312 |
| Mediana (ms) | 8.989 | 12.636 | 13.650 |
| Tiempo mínimo (ms) |
