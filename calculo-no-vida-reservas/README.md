# Cálculo Actuarial de No Vida — Reservas

ADA 3 de la materia **Cálculo Actuarial de No Vida**. El proyecto analiza una cartera de siniestros, selecciona una cartera homogénea, ajusta distribuciones de severidad y utiliza los resultados para la estimación de reservas.

## Contenido

| Archivo | Descripción |
|---|---|
| `ADA 3 FINAL.ipynb` | Versión final del análisis: limpieza, ajuste por inflación, análisis exploratorio, ajuste de distribuciones, validación y conclusión. |
| `adau3.ipynb` | Notebook exploratorio inicial sobre la base de reservas. |
| `data_ada3.csv` | Base consolidada de siniestros utilizada en el análisis. |
| `2026 BASE RESERVAS.xlsx` | Libro de trabajo con la base de reservas. |

## Notas

- La versión original del notebook leía un archivo desde una ruta absoluta de Windows. Ahora usa la copia local `data_ada3.csv`, por lo que puede ejecutarse en cualquier equipo.
- El notebook importa `mi_libreria.exploratory`. Como la librería personal original no es pública, el repositorio incluye `mi_libreria/exploratory.py` con las funciones necesarias.
- Se requieren `pandas`, `numpy`, `matplotlib`, `seaborn` y `scipy`.
