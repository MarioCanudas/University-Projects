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

- La versión original del notebook lee un archivo desde una ruta absoluta de Windows. Los datos equivalentes están en `data_ada3.csv` y `2026 BASE RESERVAS.xlsx`, por lo que la ruta debe actualizarse para ejecutarlo en otro equipo.
- El notebook importa `mi_libreria.exploratory`, una librería personal no incluida en el repositorio.
- Se requieren `pandas`, `numpy`, `matplotlib`, `seaborn` y `scipy`.
