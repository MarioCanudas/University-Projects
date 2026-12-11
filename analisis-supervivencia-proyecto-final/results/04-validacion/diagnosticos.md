# Validación y diagnóstico del modelo final (salida cruda de R)

```text
=== 6. VALIDACIÓN Y DIAGNÓSTICO DEL MODELO FINAL ===

--- 4.1 Riesgos proporcionales (cox.zph, transform = 'km') ---
Prueba por factor (terms = TRUE):
             chisq df    p
edad_emision 4.624  4 0.33
genero       0.717  1 0.40
fumador      1.579  2 0.45
producto     1.080  3 0.78
GLOBAL       8.665 10 0.56

Prueba por parámetro individual (terms = FALSE):
                        chisq df    p
edad_emision66-70      0.4076  1 0.52
edad_emision71-75      1.6969  1 0.19
edad_emision76-80      0.0847  1 0.77
edad_emision81-85      1.9862  1 0.16
generoFemenino         0.7169  1 0.40
fumadorFumador         0.6128  1 0.43
fumadorDesconocido     0.8198  1 0.37
productoVida entera    0.0899  1 0.76
productoVida universal 0.6590  1 0.42
productoOtro           0.6325  1 0.43
GLOBAL                 8.6652 10 0.56

--- 4.2 Linealidad en el predictor ---
No aplica evaluación funcional continua (martingala/splines): las 4 covariables son categóricas.

--- 4.3 Residuales deviance y martingala ---
Deviance: rango [-2.636, 3.186] | |dev| > 2: 78 (7.80%) | |dev| > 3: 3
Primeros 10 índices con |dev| > 2: 6 23 36 42 66 68 76 85 88 99 
Martingala: rango [-4.149, 0.998]

--- 4.4 Influencia (DFBETA, DFBETAS y sensibilidad) ---
Rango DFBETA [-0.2794, 0.2763] | Rango DFBETAS [-0.5096, 0.3886] | ¿|DFBETAS| > 2?: FALSE

Observación con mayor |DFBETAS| por coeficiente:
 [1] 580 980 277 756 742 478 864  49 584 580

Análisis de sensibilidad al retirar una a una las observaciones señaladas:
 observacion max_abs_delta_beta max_pct_cambio_HR
         580             0.0293              2.97
         980             0.0620              6.39
         277             0.0905              9.47
         756             0.8306            129.48
         742             0.0202              2.00
         478             0.0783              8.14
         864             0.0364              3.71
          49             0.0469              4.81
         584             0.0972             10.21

--- 4.5 Residuales de Cox-Snell ---
Número de eventos/censuras: 1000 | Número de residuales: 1000 
Ajuste Cox-Snell (r_C <= 3.0): R^2 = 0.9985 | Error abs. medio = 0.0163 | max(r_C) = 5.149
```
