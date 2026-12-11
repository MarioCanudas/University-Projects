# Modelo de Cox: algoritmo de Collett y ajuste final (salida cruda de R)

```text
=== 4. ALGORITMO DE COLLETT (ALPHA = 0.10) ===

--- Paso 1: Modelos univariados (razón de verosimilitudes por covariable) ---
     variable gl     G2 p_valor pasa
 edad_emision  4 38.678 0.00000 TRUE
       genero  1 14.585 0.00013 TRUE
      fumador  2  5.081 0.07882 TRUE
     producto  3 92.485 0.00000 TRUE

--- Paso 1: Coeficientes individuales (prueba de Wald) ---
     variable                termino    beta     HR      z  p_wald
 edad_emision      edad_emision66-70  0.2186 1.2443  2.459 0.01392
 edad_emision      edad_emision71-75  0.9198 2.5087  6.486 0.00000
 edad_emision      edad_emision76-80  0.4191 1.5207  1.882 0.05985
 edad_emision      edad_emision81-85  0.5407 1.7172  0.763 0.44565
       genero         generoFemenino -0.3083 0.7347 -3.727 0.00019
      fumador         fumadorFumador  0.3358 1.3990  2.320 0.02036
      fumador     fumadorDesconocido  0.0661 1.0683  0.630 0.52885
     producto    productoVida entera -1.0826 0.3387 -6.284 0.00000
     producto productoVida universal  0.2204 1.2465  1.289 0.19755
     producto           productoOtro -0.6519 0.5211 -8.147 0.00000
Retenidas en Paso 1 (p < 0.10): edad_emision, genero, fumador, producto 
Descartadas en Paso 1: Ninguna 

--- Paso 2: Modelo múltiple y prueba de razón de verosimilitudes al omitir cada variable ---
 variable_omitida gl      G2 p_valor mantener
     edad_emision  4  62.043 0.00000     TRUE
           genero  1  20.592 0.00001     TRUE
          fumador  2  10.371 0.00560     TRUE
         producto  3 119.622 0.00000     TRUE
Todas las covariables aportan de forma significativa (p < 0.10); ninguna se elimina.

--- Paso 3: Reconsideración de variables descartadas ---
No hubo covariables descartadas en el Paso 1, por lo que no quedan variables por reincorporar.

--- Paso 4: Revisión final (comparación AIC y razón de verosimilitudes) ---
           modelo  k     AIC delta_AIC    p_rv mejora_AIC
 Completo (todas) 10 9541.41      0.00      NA      FALSE
 Sin edad_emision  6 9595.46     54.04 0.00000      FALSE
       Sin genero  9 9560.01     18.59 0.00001      FALSE
      Sin fumador  8 9547.78      6.37 0.00560      FALSE
     Sin producto  7 9655.04    113.62 0.00000      FALSE
Ninguna eliminación reduce el AIC (delta_AIC > 0 en todos los casos); se retiene el modelo completo.

=== 5. MODELO FINAL DE COX AJUSTADO ===
Call:
coxph(formula = reformulate(retenidas_p1, response = "Surv(tiempo_meses, estatus)"), 
    data = data, ties = "efron", x = TRUE, y = TRUE)

  n= 1000, number of events= 801 

                           coef exp(coef) se(coef)      z Pr(>|z|)    
edad_emision66-70       0.36072   1.43436  0.09077  3.974 7.07e-05 ***
edad_emision71-75       1.16021   3.19061  0.14408  8.052 8.12e-16 ***
edad_emision76-80       0.55181   1.73640  0.22409  2.462 0.013801 *  
edad_emision81-85       0.92467   2.52103  0.71097  1.301 0.193401    
generoFemenino         -0.36662   0.69307  0.08310 -4.412 1.03e-05 ***
fumadorFumador          0.49793   1.64532  0.14606  3.409 0.000652 ***
fumadorDesconocido      0.07914   1.08236  0.10595  0.747 0.455108    
productoVida entera    -1.31419   0.26869  0.17642 -7.449 9.38e-14 ***
productoVida universal  0.27522   1.31682  0.17182  1.602 0.109191    
productoOtro           -0.73219   0.48086  0.08091 -9.049  < 2e-16 ***
---
Signif. codes:  0 ‘***’ 0.001 ‘**’ 0.01 ‘*’ 0.05 ‘.’ 0.1 ‘ ’ 1

                       exp(coef) exp(-coef) lower .95 upper .95
edad_emision66-70         1.4344     0.6972    1.2006    1.7136
edad_emision71-75         3.1906     0.3134    2.4056    4.2317
edad_emision76-80         1.7364     0.5759    1.1192    2.6940
edad_emision81-85         2.5210     0.3967    0.6258   10.1567
generoFemenino            0.6931     1.4429    0.5889    0.8157
fumadorFumador            1.6453     0.6078    1.2357    2.1907
fumadorDesconocido        1.0824     0.9239    0.8794    1.3322
productoVida entera       0.2687     3.7217    0.1901    0.3797
productoVida universal    1.3168     0.7594    0.9403    1.8441
productoOtro              0.4809     2.0796    0.4103    0.5635

Concordance= 0.627  (se = 0.01 )
Likelihood ratio test= 181.2  on 10 df,   p=<2e-16
Wald test            = 192  on 10 df,   p=<2e-16
Score (logrank) test = 199.7  on 10 df,   p=<2e-16
```
