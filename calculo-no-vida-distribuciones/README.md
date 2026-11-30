# Cálculo Actuarial de No Vida — Distribuciones

ADA 2 de la materia **Cálculo Actuarial de No Vida**. El trabajo estudia distribuciones compuestas para el monto agregado de siniestros y compara resultados analíticos con simulación.

## Contenido

| Archivo | Descripción |
|---|---|
| `ADA 2.ipynb` | Distribución compuesta de Neyman tipo A, recursión de Panjer y análisis del monto agregado. |
| `ada2.ipynb` | Simulación de una Poisson compuesta y estimación de la distribución del monto agregado. |

## Notas

- `ADA 2.ipynb` importa `mi_libreria.actuarial`. Como la librería personal original no es pública, el repositorio incluye `mi_libreria/actuarial.py`, una implementación local mínima de las recursiones que usa el notebook.
- El notebook de simulación funciona únicamente con `numpy`.
