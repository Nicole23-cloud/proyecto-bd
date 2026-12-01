
import pyodbc
import time
import statistics
from concurrent.futures import ThreadPoolExecutor

# Conexion a SQL Server
conexion = (
    "DRIVER={ODBC Driver 18 for SQL Server};"
    "SERVER=localhost;"
    "DATABASE=DATAMART_OLIST;"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

# Ejecuta una consulta y mide su tiempo
def ejecutar_consulta(usuario):
    try:
        conn = pyodbc.connect(conexion)
        cursor = conn.cursor()

        inicio = time.perf_counter()

        cursor.execute("""
            SELECT COUNT_BIG(*)
            FROM dbo.fact_ventas;
        """)

        resultado = cursor.fetchone()[0]

        fin = time.perf_counter()

        tiempo_ms = (fin - inicio) * 1000

        cursor.close()
        conn.close()

        return tiempo_ms, resultado, "Correcto"

    except Exception as e:
        return 0, 0, str(e)


# Consulta de calentamiento: no se registra
print("EJECUTANDO CALENTAMIENTO...")
ejecutar_consulta(0)
print("Calentamiento terminado.\n")


# Escenarios de concurrencia
usuarios_lista = [1, 5, 10]
repeticiones = 5

resultados_generales = {}

for cantidad_usuarios in usuarios_lista:

    tiempos_escenario = []

    print("\n====================================")
    print(f"PRUEBA CON {cantidad_usuarios} USUARIOS")
    print("====================================")

    for ronda in range(1, repeticiones + 1):

        print(f"\nRonda {ronda}")

        inicio_grupo = time.perf_counter()

        with ThreadPoolExecutor(max_workers=cantidad_usuarios) as executor:
            resultados = list(
                executor.map(
                    ejecutar_consulta,
                    range(1, cantidad_usuarios + 1)
                )
            )

        fin_grupo = time.perf_counter()

        tiempos = [
            r[0] for r in resultados
            if r[2] == "Correcto"
        ]

        exitosas = len(tiempos)

        if exitosas > 0:
            promedio = statistics.mean(tiempos)
            tiempos_escenario.extend(tiempos)

            print(f"Tiempo promedio: {promedio:.3f} ms")
        else:
            print("No hubo consultas exitosas.")

        print(f"Consultas exitosas: {exitosas}/{cantidad_usuarios}")
        print(f"Tiempo total del grupo: {(fin_grupo-inicio_grupo)*1000:.3f} ms")

    if tiempos_escenario:
        resultados_generales[cantidad_usuarios] = {
            "promedio": statistics.mean(tiempos_escenario),
            "mediana": statistics.median(tiempos_escenario),
            "minimo": min(tiempos_escenario),
            "maximo": max(tiempos_escenario),
            "exitosas": len(tiempos_escenario)
        }


# Resumen final
print("\n\n========== RESUMEN GENERAL ==========")

for usuarios, datos in resultados_generales.items():
    print(f"\nUsuarios simultaneos: {usuarios}")
    print(f"Tiempo promedio: {datos['promedio']:.3f} ms")
    print(f"Mediana: {datos['mediana']:.3f} ms")
    print(f"Tiempo minimo: {datos['minimo']:.3f} ms")
    print(f"Tiempo maximo: {datos['maximo']:.3f} ms")
    print(f"Consultas exitosas: {datos['exitosas']}")
