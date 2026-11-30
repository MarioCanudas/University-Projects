"""Recursiones actuariales para distribuciones compuestas.

Implementación mínima de las funciones usadas por los notebooks del curso.
"""

from __future__ import annotations

import numpy as np
import pandas as pd


def recursion_ab0(
    a: float,
    b: float,
    f0: float,
    tol: float = 1e-16,
    max_iter: int = 1000,
) -> pd.DataFrame:
    """Calcula una distribución de la clase (a, b, 0) por recursión.

    La recursión utilizada es ``f_k = (a + b / k) * f_{k-1}``. El resultado
    se devuelve como un DataFrame con índice ``x`` y columna ``fx``.
    """
    values = [float(f0)]
    for k in range(1, max_iter + 1):
        siguiente = (a + b / k) * values[-1]
        if abs(siguiente) < tol:
            break
        values.append(siguiente)

    return pd.DataFrame(
        {"fx": values},
        index=pd.Index(range(len(values)), name="x"),
    )


def recursion_panjer(
    a: float,
    b: float,
    f0: float,
    fx: pd.DataFrame,
    tol: float = 1e-16,
    max_iter: int = 1000,
) -> pd.DataFrame:
    """Calcula la distribución del monto agregado con la recursión de Panjer.

    ``fx`` debe ser un DataFrame con el índice ``x`` y la columna ``fx`` que
    representa la distribución de la severidad. ``f0`` es la probabilidad de
    que el número de siniestros sea cero.
    """
    severidad = fx["fx"].to_numpy(dtype=float)

    def f_x(j: int) -> float:
        return float(severidad[j]) if 0 <= j < len(severidad) else 0.0

    denominador = 1.0 - a * f_x(0)
    if denominador == 0:
        raise ValueError("La recursión no está definida: 1 - a * fx(0) = 0.")

    values = [float(f0)]
    for s in range(1, max_iter + 1):
        acumulado = 0.0
        for j in range(1, s + 1):
            acumulado += (a + b * j / s) * f_x(j) * values[s - j]
        siguiente = acumulado / denominador
        values.append(siguiente)
        if abs(siguiente) < tol:
            break

    return pd.DataFrame(
        {"fS": values},
        index=pd.Index(range(len(values)), name="s"),
    )
