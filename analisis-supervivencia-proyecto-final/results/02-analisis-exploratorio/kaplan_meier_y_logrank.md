# Análisis exploratorio: Kaplan-Meier y pruebas log-rank (salida cruda de R)

```text
=== 2. KAPLAN-MEIER GLOBAL ===
Call: survfit(formula = surv_obj ~ 1, data = data, conf.type = "plain")

        n events median 0.95LCL 0.95UCL
[1,] 1000    801   14.5    13.9    15.5
  meses n_risk eventos  S_hat IC_inf IC_sup
1     6    807     181 0.8175 0.7934 0.8415
2    12    571     218 0.5941 0.5633 0.6248
3    18    333     179 0.3972 0.3658 0.4286
4    24    175     112 0.2525 0.2231 0.2819
5    36     50      85 0.1110 0.0865 0.1354
6    48     13      21 0.0524 0.0305 0.0743

=== 3. CONTRASTES LOG-RANK POR COVARIABLE ===

--- Log-rank: edad_emision ---
Call:
survdiff(formula = reformulate(v, response = "Surv(tiempo_meses, estatus)"), 
    data = data, rho = 0)

                     N Observed Expected (O-E)^2/E (O-E)^2/V
edad_emision=60-65 717      557   612.73     5.069     21.80
edad_emision=66-70 199      165   146.61     2.306      2.83
edad_emision=71-75  58       56    25.00    38.434     40.05
edad_emision=76-80  24       21    15.35     2.081      2.13
edad_emision=81-85   2        2     1.31     0.368      0.37

 Chisq= 49  on 4 degrees of freedom, p= 6e-10 

--- Log-rank: genero ---
Call:
survdiff(formula = reformulate(v, response = "Surv(tiempo_meses, estatus)"), 
    data = data, rho = 0)

                   N Observed Expected (O-E)^2/E (O-E)^2/V
genero=Masculino 732      604      556      4.21        14
genero=Femenino  268      197      245      9.54        14

 Chisq= 14  on 1 degrees of freedom, p= 2e-04 

--- Log-rank: fumador ---
Call:
survdiff(formula = reformulate(v, response = "Surv(tiempo_meses, estatus)"), 
    data = data, rho = 0)

                      N Observed Expected (O-E)^2/E (O-E)^2/V
fumador=No fumador  811      643    660.7     0.474     2.720
fumador=Fumador      62       52     38.3     4.914     5.191
fumador=Desconocido 127      106    102.0     0.155     0.178

 Chisq= 5.6  on 2 degrees of freedom, p= 0.06 

--- Log-rank: producto ---
Call:
survdiff(formula = reformulate(v, response = "Surv(tiempo_meses, estatus)"), 
    data = data, rho = 0)

                          N Observed Expected (O-E)^2/E (O-E)^2/V
producto=Temporal       271      245    153.6      54.5      69.0
producto=Vida entera     61       40     70.7      13.3      14.8
producto=Vida universal  45       40     20.5      18.4      19.1
producto=Otro           623      476    556.2      11.6      38.4

 Chisq= 102  on 3 degrees of freedom, p= <2e-16 

--- Comparaciones por pares (Bonferroni): Producto ---

	Pairwise comparisons using Log-Rank test 

data:  data and producto 

               Temporal Vida entera Vida universal
Vida entera    5.2e-10  -           -             
Vida universal 1.000    2.8e-08     -             
Otro           1.5e-15  0.054       6.9e-07       

P value adjustment method: bonferroni

--- Comparaciones por pares (Bonferroni): Edad de emisión ---

	Pairwise comparisons using Log-Rank test 

data:  data and edad_emision 

      60-65   66-70   71-75 76-80
66-70 0.14    -       -     -    
71-75 3.0e-10 5.9e-05 -     -    
76-80 0.55    1.00    0.34  -    
81-85 1.00    1.00    1.00  1.00 

P value adjustment method: bonferroni
```
