# Aprendizaje Automático — Regresión

ADA 1 de la materia **Aprendizaje Automático**. El trabajo cubre el análisis exploratorio del conjunto de datos de viviendas de Boston y la construcción de modelos de regresión lineal, incluyendo la revisión de supuestos y la comparación de especificaciones.

## Contenido

| Archivo | Descripción |
|---|---|
| `1-investigación-ada1.md` | Notas sobre medidas de asociación: eta cuadrada, correlación punto-biserial y Spearman. |
| `2-analisis-ada1.ipynb` | Análisis exploratorio y visualización de los datos. |
| `3-modelado-ada1.ipynb` | Construcción y diagnóstico de modelos de regresión en R. |
| `ada1-pt2.ipynb` | Segunda parte del ADA 1. |
| `ADA1.R` | Script de apoyo del análisis exploratorio. |
| `LinearModelRegularization.R` | Ejercicio de modelos lineales y métodos de regularización. |
| `linearModel_limpio.R` | Versión limpia del ejercicio de regularización. |
| `Regresion lineal criterio F Mixto.R` | Ejercicio de selección de variables con criterio F mixto. |
| `forward_selection_F_mixed.R` | Función de selección hacia adelante usada por `ADA1.R` y por el ejercicio de criterio F mixto. |

## Notas

- El conjunto de datos de Boston se obtiene desde `ISLR2` o se genera dentro del notebook; no se incluye un CSV local.
- Los notebooks de Python requieren `numpy`, `pandas`, `matplotlib` y `scikit-learn`. Los scripts de R requieren paquetes como `ISLR2`, `car`, `lmtest`, `nortest`, `glmnet` y `MASS`.
