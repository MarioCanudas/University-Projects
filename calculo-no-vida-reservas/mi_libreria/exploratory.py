"""Utilidades exploratorias mínimas usadas por el notebook ADA 3."""

from __future__ import annotations

import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from scipy import stats


def analisis_descriptivo(datos) -> pd.DataFrame:
    """Devuelve un resumen descriptivo de una serie o columna numérica."""
    serie = pd.Series(datos).dropna().astype(float)
    resumen = {
        "n": int(serie.size),
        "media": serie.mean(),
        "mediana": serie.median(),
        "desv_est": serie.std(),
        "varianza": serie.var(),
        "minimo": serie.min(),
        "maximo": serie.max(),
        "asimetria": serie.skew(),
        "curtosis": serie.kurt(),
    }
    return pd.DataFrame(resumen, index=["valor"]).T


def ks(datos, dist, n_sim: int = 1000) -> tuple[float, float]:
    """Calcula la prueba de Kolmogorov-Smirnov ajustando ``dist`` a los datos.

    ``n_sim`` se conserva por compatibilidad con la firma original. La
    implementación usa el valor p asintótico de ``scipy.stats.kstest`` para
    que el notebook sea rápido y reproducible.
    """
    muestra = np.asarray(pd.Series(datos).dropna(), dtype=float)
    parametros = dist.fit(muestra, floc=0)
    resultado = stats.kstest(muestra, dist.cdf, args=parametros)
    return float(resultado.statistic), float(resultado.pvalue)


def plots(
    datos,
    titulo: str = "",
    escala: str | None = None,
    bins: int = 20,
    figsize: tuple[float, float] = (10, 5),
):
    """Dibuja un histograma de los datos y devuelve la figura y el eje."""
    serie = pd.Series(datos).dropna().astype(float)
    valores = serie.to_numpy()
    etiqueta = "Monto"
    if escala == "miles":
        valores = valores / 1000.0
        etiqueta = "Monto (miles)"

    fig, ax = plt.subplots(figsize=figsize)
    ax.hist(valores, bins=bins, edgecolor="black", alpha=0.75)
    ax.set_title(titulo)
    ax.set_xlabel(etiqueta)
    ax.set_ylabel("Frecuencia")
    ax.grid(alpha=0.25)
    plt.tight_layout()
    return fig, ax
