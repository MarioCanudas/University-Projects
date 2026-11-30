# Análisis de Supervivencia

ADA 2 y ejercicios de modelos de Cox de la materia **Análisis de Supervivencia**. Se trabajan tiempos de falla, censura, estimación de Kaplan-Meier, modelos paramétricos y modelos de riesgos proporcionales.

## Contenido

### ADA 2 — Estimación no paramétrica y paramétrica

| Archivo | Descripción |
|---|---|
| `ada2-pt1.R` | Primera parte del ADA 2 con la base `uis`. |
| `ada2-parte2.R` | Segunda parte: análisis exploratorio y ajuste de modelos. |
| `uis.csv` | Base de datos `uis` (tratamiento de adicciones). |
| `datos.csv` | Base utilizada en la segunda parte. |
| `images/` | Gráficas generadas durante el análisis. |

### Modelos de Cox y ejercicios con otras bases

| Archivo | Descripción |
|---|---|
| `Cox-Lung.R` | Modelo de Cox con la base `lung`. |
| `Collete-Lung.R` | Ejercicio de selección de variables con `lung`. |
| `lungcode_modelocox.ipynb` | Desarrollo y diagnóstico del modelo de Cox para `lung`. |
| `Cox-TurnOver.R` | Modelo de Cox con la base `turnover`. |
| `CoxCollete-Turnover.R` | Ejercicio de Cox con `turnover`. |
| `Uis-Collete-Verificacion.R` | Verificación de supuestos con la base `uis`. |
| `uis-code.R`, `larynx.R` | Código de apoyo de los ejercicios de clase. |
| `turnover.csv` | Base de rotación de personal. |

## Notas

- Los scripts deben ejecutarse desde esta carpeta porque leen los CSV por nombre de archivo.
- Se requiere R y paquetes como `survival`, `survminer`, `KMsurv`, `MASS` y `flexsurv`.
