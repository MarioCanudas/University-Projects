import numpy as np
import pandas as pd

def exportar_ndarray_csv(
    matriz: np.ndarray,
    ruta: str,
    columnas: list[str] | None = None,
) -> None:
    """Exporta un ndarray bidimensional a un archivo CSV."""
    if matriz.ndim != 2:
        raise ValueError("La matriz debe ser un ndarray bidimensional.")

    if columnas is not None and len(columnas) != matriz.shape[1]:
        raise ValueError(
            "El número de columnas no coincide con la matriz."
        )

    pd.DataFrame(matriz, columns=columnas).to_csv(
        ruta,
        index=False,
    )