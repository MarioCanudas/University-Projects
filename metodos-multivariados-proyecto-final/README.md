# Métodos Multivariados — Proyecto Final

Proyecto final de la materia **Métodos Multivariados** (en coautoría con Emiliano Alejandro Bennetts Garcia). El estudio analiza una cartera histórica de pólizas de seguro automotriz ($n = 237$) y compara modelos de regresión lineal ordinaria (OLS completo y con selección de variables), Ridge ($L_2$) y Lasso ($L_1$) bajo validación cruzada *K-Fold* y criterios AIC/BIC para predecir la prima anual (`Prima Anual MXN`).

## Contenido

| Archivo / Carpeta | Descripción |
|---|---|
| `notebook.ipynb` | Cuaderno principal con análisis exploratorio multivariado (boxplots, densidades, curvas de Andrews, clustering jerárquico y correlaciones), modelado OLS/Ridge/Lasso y generación de gráficas. |
| `Base_Datos_Polizas_ProyFin.xlsx` | Base de datos original en Excel. |
| `data.csv` | Versión CSV de la base de datos consumida por el cuaderno. |
| `reporte.typ` | Fuente en Typst del reporte final. |
| `images/` | Gráficas organizadas por etapa (`analisis-exploratorio/`, `modelos-regresion/`, `seleccion-modelo/` e `interpretacion/`). |

## Notas

- El cuaderno lee `data.csv` por nombre de archivo, por lo que debe ejecutarse desde esta carpeta.
- Se requieren `numpy`, `pandas`, `scipy`, `scikit-learn`, `matplotlib` y `seaborn`.
- El reporte en `reporte.typ` utiliza la plantilla institucional local `@local/uady-template:0.2.0` para su compilación con Typst.
