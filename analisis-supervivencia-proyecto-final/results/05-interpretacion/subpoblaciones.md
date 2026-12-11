# Interpretación del modelo y comparación de subpoblaciones (salida cruda de R)

```text
=== 7. INTERPRETACIÓN DEL MODELO (COEFICIENTES, RIESGO Y SUBPOBLACIONES) ===

Efectos sobre la función de riesgo h(t | X) respecto a la categoría de referencia:
                termino    beta     HR IC_95_inf IC_95_sup cambio_pct p_valor
      edad_emision66-70  0.3607 1.4344    1.2006    1.7136      43.44 0.00007
      edad_emision71-75  1.1602 3.1906    2.4056    4.2317     219.06 0.00000
      edad_emision76-80  0.5518 1.7364    1.1192    2.6940      73.64 0.01380
      edad_emision81-85  0.9247 2.5210    0.6258   10.1567     152.10 0.19340
         generoFemenino -0.3666 0.6931    0.5889    0.8157     -30.69 0.00001
         fumadorFumador  0.4979 1.6453    1.2357    2.1907      64.53 0.00065
     fumadorDesconocido  0.0791 1.0824    0.8794    1.3322       8.24 0.45511
    productoVida entera -1.3142 0.2687    0.1901    0.3797     -73.13 0.00000
 productoVida universal  0.2752 1.3168    0.9403    1.8441      31.68 0.10919
           productoOtro -0.7322 0.4809    0.4103    0.5635     -51.91 0.00000

Perfiles comparados y razón de riesgo respecto al perfil de referencia (B):
                       edad_emision    genero    fumador    producto      lp
Perfil A (Bajo riesgo)        60-65  Femenino No fumador Vida entera -1.6808
Perfil B (Referencia)         60-65 Masculino No fumador    Temporal  0.0000
Perfil C (Alto riesgo)        71-75 Masculino    Fumador    Temporal  1.6581
                       HR_vs_ref cambio_pct_vs_ref
Perfil A (Bajo riesgo)    0.1862            -81.38
Perfil B (Referencia)     1.0000              0.00
Perfil C (Alto riesgo)    5.2496            424.96

Razones de riesgo directas: HR(C vs A) = 28.19 | HR(C vs B) = 5.25 | HR(B vs A) = 5.37

Medianas de supervivencia estimadas (meses) por subpoblación:
                       median 0.95LCL 0.95UCL
Perfil A (Bajo riesgo)  34.33   27.00   49.20
Perfil B (Referencia)   11.36   10.33   12.70
Perfil C (Alto riesgo)   3.72    3.06    5.26

Probabilidades de supervivencia S(t) estimadas en meses clave:
 meses Perfil_A Perfil_B Perfil_C
     6   0.9505   0.7614   0.2391
    12   0.8696   0.4721   0.0195
    24   0.6607   0.1080   0.0000
    36   0.4788   0.0192   0.0000
```
