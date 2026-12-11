# Proyección Actuarial de Pensiones

Proyecto de la materia **Seguro Social y Pensiones Privadas**. Consiste en una valoración actuarial al 31/12/2026 con proyección mensual, matrices de supervivencia, matrices de reemplazo y estimación de obligaciones por pensiones.

## Contenido

| Archivo | Descripción |
|---|---|
| `proyecto.ipynb` | Notebook principal: datos, supuestos, motor actuarial, consolidación anual y lectura de resultados. |
| `reemplazo.py` | Funciones auxiliares para matrices de permanencia, bajas y cohortes de reemplazo. |
| `help.py` | Utilidades para exportar matrices a CSV. |
| `test.py` | Auditoría y reproducción de la matriz de reemplazo del ejercicio en Excel. |
| `nomina.csv` | Censo de empleados activos. |
| `pensiones.csv` | Censo de pensionados. |
| `demograficos.csv` | Base biométrica de mortalidad por edad y sexo. |
| `matrices_actuariales_OLS.xlsx` | Libro de salida previo con las matrices actuariales. |
| `ADA3_Canudas_Mario.xlsx` | Libro de trabajo del ADA 3 utilizado por `test.py`. |
| `resultado/` | Archivos CSV exportados por el notebook y libro final `valuacion_actuarial_OLS_final.xlsx`. |
| `reporte/` | Fuente en Typst (`main.typ`, `template.typ`, `referencias.bib`) y gráficas del reporte actuarial (`imagenes/`). |
| `OLS.pdf`, `Rúbrica-2026.pdf`, `anexo.docx` | Documentación y material de apoyo del proyecto. |

## Notas

- El notebook lee los CSV por nombre de archivo y exporta sus salidas a `resultado/`, por lo que debe ejecutarse desde esta carpeta.
- El reporte en `reporte/main.typ` puede compilarse localmente con Typst desde la carpeta `reporte/`.
- Se requieren `pandas`, `numpy`, `openpyxl` y `matplotlib`.
- `test.py` requiere `openpyxl` para leer el libro `ADA3_Canudas_Mario.xlsx`.
