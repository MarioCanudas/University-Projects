# Aprendizaje Automático — Proyecto Final

Proyecto final de la materia **Aprendizaje Automático**. El estudio construye, ajusta y evalúa cuatro modelos de clasificación binaria (Bagging, Random Forest, XGBoost y SVM con kernel radial) para predecir la probabilidad de impago en tarjetas de crédito sobre la base pública *Default of Credit Card Clients* (UCI Machine Learning Repository, ID 350).

## Contenido

| Archivo / Carpeta | Descripción |
|---|---|
| `notebook-canudas-mario.ipynb` | Cuaderno principal con análisis exploratorio, ajuste por validación cruzada, calibración de umbral, bootstrap estratificado y generación de gráficas. |
| `codigo.qmd` | Fuente Quarto reproducible equivalente al cuaderno principal. |
| `data.csv` | Copia local de la base de datos (30,000 registros y 23 variables explicativas). |
| `reporte.typ` | Fuente en Typst del reporte final. |
| `refs.bib` | Referencias bibliográficas en BibTeX. |
| `images/` | Gráficas generadas por etapa (`analisis-exploratorio/`, `modelos/` y `evaluacion/`). |

## Notas

- El cuaderno descarga los datos directamente desde UCI mediante `ucimlrepo` (`fetch_ucirepo(id=350)`).
- Se requieren `numpy`, `pandas`, `matplotlib`, `seaborn` (>= 0.13), `scipy`, `scikit-learn`, `xgboost` y `ucimlrepo`.
- El reporte en `reporte.typ` utiliza la plantilla institucional local `@local/uady-template:0.2.0` para su compilación con Typst.
