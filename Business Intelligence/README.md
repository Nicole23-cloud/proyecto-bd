# BI-08. Evaluación del rendimiento mediante ejecuciones repetidas y caché

Prueba de rendimiento en **SQL Server** sobre la tabla `dbo.fact_ventas` de la base `DATAMART_OLIST`, para analizar la estabilidad de los tiempos de respuesta cuando se ejecuta la misma consulta de forma consecutiva.

## Objetivo

Evaluar el rendimiento de SQL Server mediante la ejecución repetida de una consulta, analizando la estabilidad de los tiempos de respuesta y el posible aprovechamiento de la caché del motor.

## Hipótesis

- **H1:** el tiempo promedio por consulta se mantiene estable entre las cinco ejecuciones, con una variación menor al 5 % entre el promedio más bajo y el más alto.
- **H2:** las ejecuciones posteriores a la primera no son más lentas que esta, porque SQL Server puede reutilizar desde memoria las páginas ya leídas.
- **H0:** los tiempos varían de forma importante (5 % o más) y no muestran un patrón asociado a la caché.

## Archivos

| Archivo | Descripción |
|---|---|
| `BI-08_con_hipotesis.docx` | Informe con objetivo, hipótesis, código, resultados, análisis, conclusión y capturas |
| `README_BI-08.md` | Este archivo |

## Requisitos

- Microsoft SQL Server y SQL Server Management Studio (SSMS).
- Base de datos `DATAMART_OLIST` con la tabla `dbo.fact_ventas`.
- Permiso de lectura sobre la tabla. La prueba no modifica ni elimina registros.

## Cómo ejecutar

1. Abrir una nueva consulta en SSMS y seleccionar `DATAMART_OLIST`.
2. Pegar y ejecutar el bloque SQL de la sección 4 del informe (un único bloque que automatiza todo).
3. El código usa dos bucles: uno externo (5 ejecuciones) y uno interno (100 consultas `COUNT_BIG(*)` por ejecución).
4. Al terminar muestra dos resultados: el detalle de las 5 ejecuciones y el resumen (promedio general, mínimo y máximo).

## Metodología

- 5 ejecuciones × 100 consultas = **500 consultas** en total.
- Se mide el tiempo total de cada grupo con `SYSDATETIME()` y `DATEDIFF_BIG` (en milisegundos).
- Se calcula el promedio por consulta dividiendo entre 100.
- No se limpió la caché del servidor.

## Resultados

| Prueba | Consultas | Registros | Tiempo total (ms) | Promedio (ms) |
|---|---|---|---|---|
| 1 | 100 | 108 638 | 865.324 | 8.653 |
| 2 | 100 | 108 638 | 854.984 | 8.550 |
| 3 | 100 | 108 638 | 842.603 | 8.426 |
| 4 | 100 | 108 638 | 849.292 | 8.493 |
| 5 | 100 | 108 638 | 851.237 | 8.512 |

- Promedio general: **8.5268 ms** por consulta.
- Mínimo: 8.426 ms. Máximo: 8.653 ms. Diferencia: 0.227 ms.

## Conclusiones

- Los tiempos fueron estables: la diferencia entre el mejor y el peor promedio es de unos 2.7 %, por debajo del 5 % planteado en H1.
- La primera ejecución fue la más lenta, lo que es coherente con H2, aunque la diferencia es pequeña.
- **Limitación:** no se comparó caché fría contra caché caliente, por lo que la estabilidad no puede atribuirse únicamente a la caché.
