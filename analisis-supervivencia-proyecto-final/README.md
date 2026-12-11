# Análisis de Supervivencia — Proyecto Final

Proyecto final de la materia **Análisis de Supervivencia**. Modela el tiempo hasta el fallecimiento de asegurados de edad avanzada (60 años o más, submuestra de $n = 1{,}000$ pólizas) mediante estimación no paramétrica de Kaplan-Meier, pruebas *log-rank*, selección de covariables con el algoritmo de Collett para el modelo de riesgos proporcionales de Cox y validación completa de supuestos.

## Contenido

| Archivo / Carpeta | Descripción |
|---|---|
| `proyecto-final.R` | Script reproducible en R con análisis exploratorio, ajuste del modelo de Cox, diagnósticos y exportación de resultados y gráficas. |
| `datosMarioCanudas.xlsx` | Base de datos analizada (1,000 registros y 4 covariables de suscripción). |
| `reporte.typ` | Fuente en Typst del reporte final. |
| `images/` | Gráficas exportadas por etapa (`analisis-exploratorio/`, `validacion/` e `interpretacion/`). |
| `results/` | Tablas y resúmenes numéricos generados en Markdown (`01-datos/` a `05-interpretacion/`). |

## Notas

- El script debe ejecutarse desde esta carpeta porque lee `datosMarioCanudas.xlsx` por ruta relativa.
- Se requiere R con los paquetes `readxl`, `survival` y `survminer`.
- El reporte en `reporte.typ` utiliza la plantilla institucional local `@local/uady-template:0.2.0` para su compilación con Typst.
