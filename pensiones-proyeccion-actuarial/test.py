"""Reproduce y audita la matriz de reemplazo del ejercicio en Excel.

Flujo del cálculo
-----------------
1. Se extraen las probabilidades qx por edad de ``EMSSAx-09``.
2. Se construye la matriz triangular de supervivencia ``P``:
   ``P[edad_destino, edad_origen] = nP_x``.
3. Para cada empleado de ``Gen Actual`` se toma su columna de ``P`` y se
   proyecta su permanencia durante 100 años, excluyendo a quien ya alcanzó
   los 65 años.
4. Se lee el empleado modelo de ``Reemplazo`` y se usa su perfil de
   supervivencia para propagar cada cohorte de reemplazo.
5. La diagonal se obtiene como los reemplazos necesarios para conservar la
   nómina inicial:

   ``reemplazos_t,t = nómina_inicial - activos_originales_t
                      - reemplazos_de_cohortes_anteriores_t``.

6. Se compara la matriz calculada con ``Reemplazo!Y9:DT108``.

Convención de índices
---------------------
``EMSSAx-09`` contiene las edades 0..110 en las filas 4..114. La edad es,
por tanto, un índice absoluto de ``P``: una persona de edad ``x`` comienza
en ``P[:, x]``. Usar ``P[:, x - 1]`` desplaza toda su supervivencia un año.
"""

from pathlib import Path

import numpy as np
import openpyxl


BASE = Path(__file__).resolve().parent
EXCEL = BASE / "ADA3_Canudas_Mario.xlsx"
TOLERANCIA = 1e-12
EDAD_RETIRO = 65
ANOS_PROYECCION = 100


def matriz_supervivencia(qx: np.ndarray) -> np.ndarray:
    """Construye ``P`` a partir de qx usando supervivencia anual acumulada.

    La diagonal vale 1 porque ``0P_x = 1``. Para cada año posterior se
    multiplica la supervivencia anterior por ``1 - qx`` de la edad anterior:

    ``P[x + n, x] = P[x + n - 1, x] * (1 - qx[x + n - 1])``.
    """
    matriz = np.eye(len(qx), dtype=np.float64)
    for edad_origen in range(len(qx)):
        for edad_destino in range(edad_origen + 1, len(qx)):
            matriz[edad_destino, edad_origen] = (
                matriz[edad_destino - 1, edad_origen]
                * (1.0 - qx[edad_destino - 1])
            )
    return matriz


def calcular_matriz() -> tuple[np.ndarray, np.ndarray]:
    """Devuelve la matriz reproducida y la matriz calculada en Excel.

    Los rangos se mantienen explícitos para que puedan auditarse:
    ``EMSSAx-09!B4:C114`` contiene qx de hombres y mujeres;
    ``Gen Actual!C3:C7`` y ``E3:E7`` contienen edad y género; ``Reemplazo!B2``
    y ``B4`` contienen edad y género del modelo; y ``Y9:DT108`` es la matriz
    de referencia de 100 filas por 100 columnas.
    """
    libro = openpyxl.load_workbook(EXCEL, data_only=True, read_only=False)
    # Una fila por edad: fila 4 corresponde a edad 0 y fila 114 a edad 110.
    filas_qx = list(
        libro["EMSSAx-09"].iter_rows(
            min_row=4, max_row=114, min_col=1, max_col=3, values_only=True
        )
    )
    qx_hombres = np.array([fila[1] for fila in filas_qx], dtype=np.float64)
    qx_mujeres = np.array([fila[2] for fila in filas_qx], dtype=np.float64)
    if len(qx_hombres) != 111 or len(qx_mujeres) != 111:
        raise ValueError("EMSSAx-09 debe contener las edades 0..110.")

    # La hoja no tiene pensionados; estas cinco filas son toda la nómina.
    nomina = libro["Gen Actual"]
    edades = np.array(
        [nomina.cell(fila, 3).value for fila in range(3, 8)], dtype=int
    )
    generos = [nomina.cell(fila, 5).value for fila in range(3, 8)]
    # P_hombres y P_mujeres se calculan separadamente porque tienen qx
    # distintos. La clave coincide con el código de género de Gen Actual.
    matrices = {
        "M": matriz_supervivencia(qx_hombres),
        "F": matriz_supervivencia(qx_mujeres),
    }

    # tpx_nomina[j][t] es la probabilidad de que el empleado j sobreviva
    # t años desde la fecha de valuación. Se conserva el formato del notebook:
    # los ceros iniciales de la columna P se eliminan y luego se alinea t=0.
    tpx_nomina = []
    for edad, genero in zip(edades, generos):
        # Importante: edad, no edad - 1. La tabla qx está indexada desde 0.
        perfil = matrices[genero][:, edad]
        perfil = perfil[perfil != 0]
        tpx = np.zeros(100, dtype=np.float64)
        tpx[: min(len(perfil), 100)] = perfil[:100]
        tpx_nomina.append(tpx)

    # El modelo representa a la nueva persona que entra en cada cohorte.
    reemplazo = libro["Reemplazo"]
    edad_modelo = int(reemplazo["B2"].value)
    genero_modelo = reemplazo["B4"].value
    perfil_modelo = matrices[genero_modelo][:, edad_modelo]

    # Filas = año de proyección; columnas = año de entrada de una cohorte.
    matriz_calculada = np.zeros(
        (ANOS_PROYECCION, ANOS_PROYECCION), dtype=np.float64
    )
    for año in range(ANOS_PROYECCION):
        # Activos originales que siguen activos: se aplica su tpx solo antes
        # del retiro. Después de 65 años ya no forman parte de esta matriz.
        activos = sum(
            tpx[año] * (edad + año < EDAD_RETIRO)
            for edad, tpx in zip(edades, tpx_nomina)
        )
        for cohorte in range(año):
            edad = edad_modelo + año - cohorte
            # La cohorte nacida en 'cohorte' envejece año a año. Su aporte
            # es la diagonal de origen multiplicada por su supervivencia.
            if edad < EDAD_RETIRO:
                matriz_calculada[año, cohorte] = (
                    matriz_calculada[cohorte, cohorte] * perfil_modelo[edad]
                )
        # Se completa la diagonal con la cantidad necesaria para mantener
        # constante la nómina inicial después de bajas y supervivencia.
        matriz_calculada[año, año] = max(
            len(edades) - activos - matriz_calculada[año, :año].sum(), 0.0
        )

    # Excel comienza la matriz en Y9: columna 25, fila 9. Las celdas vacías
    # representan ceros fuera de la diagonal/cascada.
    matriz_excel = np.array(
        [
            [
                reemplazo.cell(9 + año, 25 + cohorte).value or 0.0
                for cohorte in range(100)
            ]
            for año in range(100)
        ],
        dtype=np.float64,
    )
    return matriz_calculada, matriz_excel


if __name__ == "__main__":
    # La comparación usa una tolerancia porque las multiplicaciones de
    # punto flotante pueden diferir en los últimos bits, aunque el cálculo
    # sea matemáticamente idéntico.
    calculada, esperada = calcular_matriz()
    diferencia = np.abs(calculada - esperada)
    max_diferencia = diferencia.max()
    celdas_distintas = int(np.count_nonzero(diferencia > TOLERANCIA))
    print(f"Máxima diferencia absoluta: {max_diferencia:.17g}")
    print(f"Celdas fuera de tolerancia: {celdas_distintas}")
    if celdas_distintas:
        raise SystemExit("La matriz no coincide al 100% con Excel.")
    print("La matriz coincide al 100% con Excel dentro de la tolerancia.")