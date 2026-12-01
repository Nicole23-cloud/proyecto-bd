# Business Intelligence – Proyecto Olist

## Descripción

Esta carpeta contiene el desarrollo de la solución de Business Intelligence (BI) del proyecto Olist, orientada al análisis y optimización de la gestión de ventas.

La solución utiliza un Data Mart implementado en SQL Server y Power BI para transformar los datos comerciales en información útil para el análisis del desempeño de los vendedores y el posicionamiento en el mercado.

El análisis considera únicamente los pedidos entregados, permitiendo trabajar con información correspondiente a ventas concretadas.

## Objetivo

Implementar una solución de Business Intelligence que permita analizar la información de ventas de Olist mediante un modelo dimensional y reportes interactivos, facilitando la evaluación del desempeño comercial.

## Herramientas utilizadas

- **SQL Server:** almacenamiento y gestión del Data Mart.
- **Power BI:** elaboración de reportes y visualizaciones interactivas.
- **SQL:** consultas y operaciones para la preparación y análisis de los datos.

## Data Mart

Se desarrolló una base de datos denominada `DATAMART_OLIST`, organizada mediante un modelo dimensional compuesto por una tabla de hechos y dimensiones.

### Tablas implementadas

| Tabla | Registros |
|---|---:|
| `fact_ventas` | 108638 |
| `dim_cliente` | 96478 |
| `dim_vendedor` | 2970 |
| `dim_producto` | 31621 |
| `dim_tiempo` | 612 |

La tabla de hechos `fact_ventas` contiene la información de las ventas y se relaciona con las dimensiones para facilitar el análisis desde diferentes perspectivas.

## Análisis en Power BI

Se desarrollaron visualizaciones e indicadores para explorar la información comercial de Olist.

El análisis permite examinar aspectos como:

- Desempeño de los vendedores.
- Comportamiento de las ventas.
- Participación de los productos.
- Distribución de las ventas por ubicación.
- Evolución de las ventas a través del tiempo.

Asimismo, se incorporaron filtros para facilitar la exploración de los datos por año, categoría de producto y estado.

## Indicadores económicos

Se obtuvieron los siguientes valores a partir de la tabla de hechos:

| Indicador | Valor |
|---|---:|
| Suma de precios | 13,045,530.90 |
| Suma de fletes | 2,170,889.01 |
| Registros de ventas | 108,638 |

## Experimentos

En esta carpeta también se encuentran experimentos realizados para evaluar el rendimiento y comportamiento del entorno de Business Intelligence.

Estas pruebas permiten comparar resultados, medir tiempos de ejecución y analizar el comportamiento de las consultas bajo diferentes condiciones.

## Alcance

La solución BI se centra en los pedidos entregados y en el análisis de la información comercial disponible en el conjunto de datos de Olist.

Su finalidad es proporcionar una visión organizada de las ventas y del desempeño de los vendedores mediante indicadores y visualizaciones que faciliten la interpretación de los resultados.

## Resultado

Se obtuvo un Data Mart estructurado en SQL Server y una solución de análisis en Power BI, que permiten consultar y visualizar la información comercial de Olist desde distintas perspectivas.
