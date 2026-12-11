#import "@local/uady-template:0.2.0": *

#show figure.where(kind: table): set text(size: 8.5pt)

#show: reporte.with(
  titulo: "Modelación de mortalidad de asegurados de edad avanzada mediante el modelo de Cox",
  titulo-corto: "Modelación de mortalidad de asegurados",
  subtitulo: "Proyecto final",
  fecha: "13 de diciembre de 2026",
  autor: "Canudas Zertuche Mario Alexis",
  curso: "Análisis de supervivencia",
  profesor: "Dr. José Luis Batún Cutz",
  universidad: "Universidad Autónoma de Yucatán",
  facultad: "Facultad de Matemáticas",
  logo: logo-uady,
  indice: false,
)

= Introducción

En la administración actuarial de los seguros de vida resulta fundamental comprender el comportamiento de la mortalidad en adultos mayores, ya que la edad de contratación y las características de suscripción determinan la suficiencia de las tarifas y la constitución de las reservas técnicas. Con base en el estudio de Zhu, Hoag, Julien y Cui (Transamerica Reinsurance) sobre mortalidad de asegurados de $60$ años o más —cuyo diseño original comprende $66","989$ pólizas emitidas entre 1997 y 2000 con $99.37\%$ de censura—, este trabajo analiza una submuestra de $n = 1","000$ pólizas con menor proporción de censura para modelar el tiempo hasta el fallecimiento e identificar qué factores explican variaciones en la función de riesgo y en la supervivencia.

== Descripción de los datos

La base cuenta con $1","000$ registros completos sin valores faltantes; tras descartar la columna auxiliar de identificador de póliza, se trabajó con la respuesta y cuatro covariables de suscripción. El tiempo de vida $T$ mide los meses transcurridos desde la fecha de emisión de la póliza (origen $t = 0$) hasta el fallecimiento del asegurado, registrado como reclamo por beneficio de muerte. El indicador de evento toma $delta_i = 1$ al observarse la muerte ($801$ casos; $80.10\%$) y $delta_i = 0$ ante censura por la derecha causada por el cierre del estudio o la terminación previa de la póliza ($199$ casos; $19.90\%$).

Las cuatro covariables provienen originalmente como factores categóricos en la base (@tbl:covariables). En la condición de fumador, la categoría _Desconocido_ agrupa las pólizas emitidas sin declaración registrada de hábito tabáquico. En el tipo de producto se distinguen cuatro modalidades contractuales: el seguro _Temporal_, que otorga cobertura por un plazo determinado; _Vida entera_, de carácter vitalicio con primas niveladas; _Vida universal_, con cobertura permanente y flexibilidad en primas y beneficios; y _Otro_, que reúne planes híbridos o no clasificados en los rubros anteriores. En la submuestra no existen pólizas en el tramo 86+ y el tramo 81–85 concentra únicamente $2$ registros (ambos fallecimientos); por ello, el modelo completo estima $10$ parámetros indicadores.

#tabla(
  caption: [Covariables categóricas, categorías de referencia y frecuencias en la submuestra ($n = 1","000$).],
  columns: (1.30fr, 1.30fr, 0.85fr, 1.85fr),
  align: (left, left, left, left),
  [*Covariable*], [*Categorías*], [*Referencia*], [*Frecuencia ($n$ / %)*],
  [Edad de emisión (años)], [60–65, 66–70, 71–75, 76–80, 81–85], [60–65], [60–65: 717 ($71.70\%$); 66–70: 199 ($19.90\%$); 71–75: 58 ($5.80\%$); 76–80: 24 ($2.40\%$); 81–85: 2 ($0.20\%$)],
  [Género], [Masculino, Femenino], [Masculino], [Masculino: 732 ($73.20\%$); Femenino: 268 ($26.80\%$)],
  [Condición de fumador], [No fumador, Fumador, Desconocido], [No fumador], [No fumador: 811 ($81.10\%$); Fumador: 62 ($6.20\%$); Desconocido: 127 ($12.70\%$)],
  [Tipo de producto], [Temporal, Vida entera, Vida universal, Otro], [Temporal], [Temporal: 271 ($27.10\%$); Vida entera: 61 ($6.10\%$); Vida universal: 45 ($4.50\%$); Otro: 623 ($62.30\%$)],
) <tbl:covariables>

== Justificación del análisis de supervivencia

El análisis de supervivencia es indispensable por tres razones. Primero, el tiempo hasta el fallecimiento $T > 0$ suele presentar fuerte asimetría, lo que invalida los supuestos de normalidad de la regresión lineal. Segundo, el $19.90\%$ de los registros está censurado por la derecha, de modo que excluirlos o tratarlos como fallecimientos sesgaría la estimación de la mortalidad; el estimador de Kaplan-Meier y la verosimilitud parcial de Cox aprovechan su tiempo en riesgo bajo censura no informativa. Tercero, el modelo de riesgos proporcionales evalúa simultáneamente el efecto de múltiples características sobre $h(t)$ y permite proyectar $S(t)$ para tarificación y reservas.

= Análisis exploratorio

El seguimiento observado abarca de $0.05$ a $58.72$ meses. Dado que el $19.90\%$ de censura impide que los tiempos brutos reflejen la distribución real del tiempo de vida $T$, la exploración se apoya en el estimador de Kaplan-Meier y en pruebas _#box[log-rank]_.

== Supervivencia global

Mediante el estimador de Kaplan-Meier (@fig:km-global), la mediana global de supervivencia es de $14.54$ meses (IC $95\%$: $[13.91, 15.47]$). La probabilidad estimada de sobrevivir más de $6$ meses es $hat(S)(6) = 0.8175$ (IC $95\%$: $[0.7934, 0.8415]$, $807$ asegurados en riesgo); al primer año desciende a $hat(S)(12) = 0.5941$ ($[0.5633, 0.6248]$); a los $18$ meses cae a $hat(S)(18) = 0.3972$ ($[0.3658, 0.4286]$); y a los $24$, $36$ y $48$ meses alcanza $0.2525$, $0.1110$ y $0.0524$, respectivamente. En términos actuariales, se estima que $40.59\%$ de las pólizas registra el fallecimiento durante el primer año de vigencia y $74.75\%$ antes de cumplir los dos años.

#imagen(
  image("images/analisis-exploratorio/km_global.png", width: 74%),
  caption: [Curva de supervivencia global de Kaplan-Meier con banda de confianza al $95\%$ e hitos en $12$, $24$ y $36$ meses.],
) <fig:km-global>

== Comparación de supervivencia por covariable

La @fig:km-estrat muestra las curvas de Kaplan-Meier estratificadas por covariable y la @tbl:logrank resume los contrastes _#box[log-rank]_ ($alpha = 0.05$) para $H_0: S_1 (t) = dots.c = S_K (t) quad forall t > 0$ frente a $H_1: exists i != j, t > 0$ tal que $S_i (t) != S_j (t)$, con $i, j in {1, dots.c, K}$ indexando las $K$ categorías de cada covariable.

#figure(
  grid(
    columns: 2,
    gutter: 6pt,
    image("images/analisis-exploratorio/km_producto.png", width: 100%),
    image("images/analisis-exploratorio/km_edad_emision.png", width: 100%),
    image("images/analisis-exploratorio/km_genero.png", width: 100%),
    image("images/analisis-exploratorio/km_fumador.png", width: 100%),
  ),
  caption: [Curvas de supervivencia de Kaplan-Meier estratificadas por tipo de producto, edad de emisión, género y condición de fumador.],
) <fig:km-estrat>

#tabla(
  caption: [Contrastes _log-rank_ por covariable ($alpha = 0.05$).],
  columns: (1.55fr, 1.05fr, 0.55fr, 1.15fr, 1.25fr),
  align: (left, right, center, right, left),
  [*Covariable*], [*Estadístico $chi^2$*], [*gl*], [*Valor-$p$*], [*Decisión*],
  [Tipo de producto], [$101.64$], [$3$], [$< 2 times 10^(-16)$], [Rechaza $H_0$],
  [Edad de emisión], [$48.97$], [$4$], [$5.93 times 10^(-10)$], [Rechaza $H_0$],
  [Género], [$13.99$], [$1$], [$1.83 times 10^(-4)$], [Rechaza $H_0$],
  [Condición de fumador], [$5.58$], [$2$], [$0.0614$], [No rechaza $H_0$],
) <tbl:logrank>

Al nivel $alpha = 0.05$, se rechaza $H_0$ para tipo de producto, edad de emisión y género: existe evidencia estadística de que la función de supervivencia poblacional del tiempo hasta el fallecimiento difiere según cada una de estas tres covariables, mientras que no hay evidencia suficiente para afirmar lo mismo respecto a la condición de fumador.

En el tipo de producto ($p < 2 times 10^(-16)$) se aprecia la mayor separación visual en toda la ventana de seguimiento: las pólizas de _Vida entera_ (mediana de $21.57$ meses; $hat(S)(12) = 74.69\%$, $hat(S)(24) = 47.14\%$; $40$ muertes observadas frente a $70.67$ esperadas) y _Otro_ (mediana de $16.58$ meses; $hat(S)(12) = 65.86\%$, $hat(S)(24) = 31.05\%$; $476$ frente a $556.23$) mantienen trayectorias superiores a las de _Temporal_ (mediana de $10.01$ meses; $hat(S)(12) = 43.80\%$, $hat(S)(24) = 9.66\%$; $245$ frente a $153.56$) y _Vida universal_ (mediana de $11.19$ meses; $hat(S)(12) = 43.40\%$, $hat(S)(24) = 12.79\%$; $40$ frente a $20.54$). Las comparaciones por pares con ajuste de Bonferroni confirman diferencias significativas entre _Temporal_ frente a _Vida entera_ ($p = 5.22 times 10^(-10)$) y _Otro_ ($p = 1.54 times 10^(-15)$), y entre _Vida universal_ frente a _Vida entera_ ($p = 2.76 times 10^(-8)$) y _Otro_ ($p = 6.88 times 10^(-7)$); no hay evidencia de diferencia entre _Temporal_ y _Vida universal_ ($p = 1.0000$) ni entre _Vida entera_ y _Otro_ ($p = 0.0539$).

En la edad de emisión ($p = 5.93 times 10^(-10)$), visualmente la curva del tramo 71–75 desciende con mayor rapidez (mediana de $7.78$ meses; $hat(S)(12) = 31.32\%$, $hat(S)(24) = 3.69\%$; $56$ muertes frente a $25.00$ esperadas) respecto a los tramos 60–65 (mediana de $15.95$ meses; $hat(S)(12) = 62.70\%$, $hat(S)(24) = 28.74\%$), 66–70 (mediana de $13.57$ meses; $hat(S)(12) = 57.04\%$, $hat(S)(24) = 20.90\%$) y 76–80 (mediana de $12.49$ meses; $hat(S)(12) = 50.00\%$, $hat(S)(24) = 13.50\%$), mientras que el escalón abrupto de 81–85 refleja únicamente $2$ registros. Al evaluar los $10$ pares con corrección de Bonferroni, resultan estadísticamente significativas solo las diferencias entre 71–75 y 60–65 ($p = 2.99 times 10^(-10)$) y entre 71–75 y 66–70 ($p = 5.85 times 10^(-5)$), sin evidencia estadística en los ocho pares restantes ($p >= 0.1446$). En cuanto al género ($K = 2$, $p = 1.83 times 10^(-4)$), las curvas coinciden al inicio y se separan a partir del séptimo mes, con mayor probabilidad de supervivencia estimada en mujeres (mediana de $17.14$ meses; $hat(S)(12) = 66.54\%$, $hat(S)(24) = 32.18\%$; $197$ muertes frente a $245.38$ esperadas) que en hombres (mediana de $13.97$ meses; $hat(S)(12) = 56.81\%$, $hat(S)(24) = 22.78\%$). Por último, en condición de fumador ($K = 3$), aunque la curva de fumadores (mediana de $10.89$ meses; $hat(S)(12) = 43.97\%$) corre por debajo de no fumadores ($14.77$ meses; $60.30\%$) y desconocido ($14.65$ meses; $61.13\%$) entre los meses $10$ y $30$, la prueba global no rechaza $H_0$ ($p = 0.0614 >= 0.05$): de manera marginal no hay evidencia suficiente al $5\%$ de diferencias poblacionales (lo que no demuestra igualdad); bajo prueba protegida se omiten contrastes por pares y se evalúa su efecto ajustado en el modelo de Cox.

= Modelo de Cox

Para modelar el efecto conjunto de las covariables sobre la tasa instantánea de fallecimiento se ajusta el modelo semiparamétrico de riesgos proporcionales de Cox con aproximación de Efron para empates:
$ h(t | bold(X)) = h_0 (t) exp(bold(beta)^top bold(X)) $ <eq:cox>
donde $h_0 (t)$ es la función de riesgo basal del perfil de referencia (60–65 años, masculino, no fumador y seguro temporal), no especificada paramétricamente, y $bold(beta)$ es el vector de $10$ parámetros estimados asociados a las variables indicadoras $bold(X)$ (por ello el modelo es semiparamétrico). Bajo el supuesto de riesgos proporcionales, para dos asegurados con perfiles $bold(X)_1$ y $bold(X)_2$, la razón de riesgos instantáneos $h(t | bold(X)_1) / h(t | bold(X)_2) = exp[bold(beta)^top (bold(X)_1 - bold(X)_2)]$ es constante en el tiempo (no depende de $t$, sin que ello implique que los riesgos individuales sean constantes).

== Algoritmo de Collett

La selección de covariables aplicó el algoritmo de Collett con nivel de significancia $alpha = 0.10$ en las pruebas de razón de verosimilitudes ($G^2$). Este umbral sigue _Modelación de datos de supervivencia: Algoritmo de construcción del modelo de Riesgos Proporcionales de Cox_ (Batún Cutz, 2026), donde se señala que Collett recomienda evitar niveles demasiado estrictos y sugiere alrededor del $10\%$ como referencia práctica.

En el Paso 1 (análisis univariado) se ajustó un modelo de Cox individual para cada covariable y se contrastó $H_0: bold(beta)_m = bold(0)$ frente a $H_1: bold(beta)_m != bold(0)$ contra el modelo nulo (@tbl:collett-p12). Las cuatro covariables resultan significativas al nivel $alpha = 0.10$, por lo que se rechaza $H_0$ y se concluye que cada una, por sí sola, se asocia con el riesgo instantáneo de fallecimiento: edad de emisión ($G^2 = 38.68$, $p = 8.12 times 10^(-8)$), género ($G^2 = 14.59$, $p = 1.34 times 10^(-4)$), tipo de producto ($G^2 = 92.49$, $p < 2 times 10^(-16)$) y condición de fumador ($G^2 = 5.08$, $p = 0.0788$, significativa al $10\%$). Así, las cuatro covariables avanzan al modelo conjunto.

En el Paso 2 (ajuste multivariado) se estimó el modelo con las cuatro covariables retenidas y se contrastó $H_0: bold(beta)_m = bold(0)$ frente a $H_1: bold(beta)_m != bold(0)$, dadas las demás covariables, al omitir cada factor de forma individual (@tbl:collett-p12). Al retirar cualquiera de ellos, la prueba de razón de verosimilitudes rechaza $H_0$ ($p <= 0.0056 < 0.10$), lo que indica que todas siguen siendo significativas en presencia de las demás: edad de emisión ($p = 1.08 times 10^(-12)$), género ($p = 5.68 times 10^(-6)$) y tipo de producto ($p < 2 times 10^(-16)$) aportan información adicional relevante, y la condición de fumador gana significancia ($p = 0.0056$ frente a $0.0788$ univariado) una vez controladas las otras tres características. Por tanto, ninguna variable se elimina. En el Paso 3 no hubo covariables descartadas en el Paso 1 por reincorporar. Finalmente, en el Paso 4 (revisión final), omitir cualquier covariable empeora significativamente la verosimilitud ($p <= 0.0056$) y aumenta el criterio de Akaike ($Delta "AIC" >= +6.37$, hasta $+113.62$ sin tipo de producto); además, al evaluar las seis interacciones de dos vías mediante razón de verosimilitudes, ninguna resultó significativa ($p >= 0.2073$; $Delta "AIC" >= +1.44$), confirmando la retención del modelo aditivo completo.

#tabla(
  caption: [Pasos 1 y 2 del algoritmo de Collett ($alpha = 0.10$): pruebas de razón de verosimilitudes univariada y por omisión.],
  columns: (1.45fr, 0.45fr, 0.85fr, 1.25fr, 0.85fr, 1.25fr, 0.80fr),
  align: (left, center, right, right, right, right, center),
  [*Covariable*], [*gl*], [*$G^2$ (P1)*], [*Valor-$p$ (P1)*], [*$G^2$ (P2)*], [*Valor-$p$ (P2)*], [*Decisión*],
  [Edad de emisión], [$4$], [$38.68$], [$8.12 times 10^(-8)$], [$62.04$], [$1.08 times 10^(-12)$], [Retener],
  [Género], [$1$], [$14.59$], [$1.34 times 10^(-4)$], [$20.59$], [$5.68 times 10^(-6)$], [Retener],
  [Condición de fumador], [$2$], [$5.08$], [$0.0788$], [$10.37$], [$0.0056$], [Retener],
  [Tipo de producto], [$3$], [$92.49$], [$< 2 times 10^(-16)$], [$119.62$], [$< 2 times 10^(-16)$], [Retener],
) <tbl:collett-p12>

== Modelo final ajustado

El modelo definitivo ($n = 1","000$, $801$ fallecimientos) es globalmente significativo: las pruebas de razón de verosimilitudes ($181.20$), Wald ($192.05$) y Score ($199.73$), todas con $10$ gl y $p < 2 times 10^(-16)$, rechazan $H_0: beta_1 = dots.c = beta_(10) = 0$ frente a $H_1: exists j in {1, dots.c, 10}$ tal que $beta_j != 0$, concluyendo que al menos una característica de suscripción modifica el riesgo de fallecimiento. La @tbl:modelo-final resume los coeficientes estimados, errores estándar y razones de riesgo del modelo final. Dado que la significancia de las cuatro covariables categóricas se estableció de forma global mediante las pruebas de razón de verosimilitudes del algoritmo de Collett (@tbl:collett-p12), cada factor se conserva íntegro con todas sus categorías indicadoras; en el tramo 81–85, la amplitud del intervalo de confianza ($[0.6258, 10.1567]$) obedece a contar solo con $2$ registros.

#tabla(
  caption: [Parámetros estimados y razones de riesgo del modelo final de Cox (referencias: 60–65 años, masculino, no fumador y temporal).],
  columns: (2.25fr, 0.62fr, 0.66fr, 0.62fr, 1.48fr, 0.78fr, 1.18fr),
  align: (left, right, right, right, center, right, right),
  [*Factor y categoría*], [*$hat(beta)$*], [*EE($hat(beta)$)*], [*HR*], [*IC $95\%$ HR*], [*Var.*], [*Valor-$p$*],
  [Edad de emisión: 66–70], [$0.3607$], [$0.0908$], [$1.4344$], [$[1.2006, 1.7136]$], [$+43.44\%$], [$7.07 times 10^(-5)$],
  [Edad de emisión: 71–75], [$1.1602$], [$0.1441$], [$3.1906$], [$[2.4056, 4.2317]$], [$+219.06\%$], [$8.12 times 10^(-16)$],
  [Edad de emisión: 76–80], [$0.5518$], [$0.2241$], [$1.7364$], [$[1.1192, 2.6940]$], [$+73.64\%$], [$0.0138$],
  [Edad de emisión: 81–85], [$0.9247$], [$0.7110$], [$2.5210$], [$[0.6258, 10.1567]$], [$+152.10\%$], [$0.1934$],
  [Género: Femenino], [$-0.3666$], [$0.0831$], [$0.6931$], [$[0.5889, 0.8157]$], [$-30.69\%$], [$1.03 times 10^(-5)$],
  [Condición de fumador: Fumador], [$0.4979$], [$0.1461$], [$1.6453$], [$[1.2357, 2.1907]$], [$+64.53\%$], [$6.52 times 10^(-4)$],
  [Condición de fumador: Desconocido], [$0.0791$], [$0.1060$], [$1.0824$], [$[0.8794, 1.3322]$], [$+8.24\%$], [$0.4551$],
  [Tipo de producto: Vida entera], [$-1.3142$], [$0.1764$], [$0.2687$], [$[0.1901, 0.3797]$], [$-73.13\%$], [$9.38 times 10^(-14)$],
  [Tipo de producto: Vida universal], [$0.2752$], [$0.1718$], [$1.3168$], [$[0.9403, 1.8441]$], [$+31.68\%$], [$0.1092$],
  [Tipo de producto: Otro], [$-0.7322$], [$0.0809$], [$0.4809$], [$[0.4103, 0.5635]$], [$-51.91\%$], [$< 2 times 10^(-16)$],
) <tbl:modelo-final>

= Validación del modelo

Las cuatro covariables son categóricas codificadas mediante variables indicadoras, por lo que no existen predictores continuos cuya forma funcional deba verificarse con residuales de martingala o _splines_.

== Supuesto de riesgos proporcionales

La prueba de Grambsch-Therneau sobre los residuales escalados de Schoenfeld (transformación Kaplan-Meier, $alpha = 0.05$) contrasta, para cada componente, $H_0: beta_j (t) = beta_j quad forall t > 0$ frente a $H_1: exists t > 0$ tal que $beta_j (t) != beta_j$, y de forma global $H_0: beta_1 (t) = beta_1, dots.c, beta_(10) (t) = beta_(10) quad forall t > 0$ frente a $H_1: exists j in {1, dots.c, 10}, t > 0$ tal que $beta_j (t) != beta_j$. Tanto la prueba global ($chi^2 = 8.665$, $10$ gl, $p = 0.56$) como los contrastes agrupados por factor ($p >= 0.33$, @tbl:schoenfeld) y las evaluaciones individuales de los $10$ parámetros ($p$ entre $0.16$ en 81–85 y $0.77$ en 76–80) no rechazan $H_0$. En la @fig:schoenfeld, las trayectorias suavizadas de $hat(beta)(t)$ permanecen próximas a una referencia horizontal constante con sus bandas de confianza cubriendo dicha trayectoria a lo largo del seguimiento (en condición de fumador el eje vertical se enfoca en $[-5, 8]$ para visualizar claramente la curva sin compresión por residuales aislados). En consecuencia, no existe evidencia contra el supuesto de riesgos proporcionales y no se requiere estratificación ni efectos dependientes del tiempo.

#tabla(
  caption: [Prueba de Grambsch-Therneau por factor y global sobre los residuales escalados de Schoenfeld ($alpha = 0.05$).],
  columns: (1.55fr, 1.05fr, 0.55fr, 0.90fr, 1.35fr),
  align: (left, right, center, right, left),
  [*Componente*], [*Estadístico $chi^2$*], [*gl*], [*Valor-$p$*], [*Conclusión*],
  [Edad de emisión], [$4.624$], [$4$], [$0.33$], [No rechaza $H_0$],
  [Género], [$0.717$], [$1$], [$0.40$], [No rechaza $H_0$],
  [Condición de fumador], [$1.579$], [$2$], [$0.45$], [No rechaza $H_0$],
  [Tipo de producto], [$1.080$], [$3$], [$0.78$], [No rechaza $H_0$],
  [*Global*], [*$8.665$*], [*$10$*], [*$0.56$*], [*No rechaza $H_0$*],
) <tbl:schoenfeld>

#imagen(
  image("images/validacion/schoenfeld.png", width: 88%),
  caption: [Residuales escalados de Schoenfeld frente al tiempo transformado (Kaplan-Meier) para las cuatro covariables del modelo final.],
) <fig:schoenfeld>

== Observaciones atípicas y ajuste individual

En la @fig:dev-mart, los residuales de devianza se distribuyen aleatoriamente alrededor de cero dentro de $[-2.636, 3.186]$: $78$ de las $1","000$ observaciones ($7.80\%$) exceden levemente $[-2, 2]$ y únicamente $3$ superan $|r_D| > 3$. Esta ligera holgura respecto al $5\%$ de referencia es consistente con la asimetría propia de una alta proporción de eventos ($80.10\%$), sin anomalías extremas. Por su parte, los residuales de martingala respetan la cota superior de $+1$ (rango $[-4.149, 0.998]$) y concentran sus valores más negativos en pólizas que sobrevivieron más allá de lo esperado para su perfil.

#imagen(
  image("images/validacion/residuales_deviance_martingala.png", width: 88%),
  caption: [Residuales de devianza (izquierda) y residuales de martingala (derecha) por índice de observación.],
) <fig:dev-mart>

== Diagnóstico de influencia y bondad de ajuste global

La @fig:inf-cs muestra la influencia estandarizada (DFBETAS, izquierda) y la bondad de ajuste global con residuales de Cox-Snell (derecha). Los cambios absolutos DFBETA permanecen en $[-0.2794, 0.2763]$ y ningún DFBETAS ($[-0.5096, 0.3886]$) alcanza las cotas críticas de $plus.minus 1$ ni $plus.minus 2$. En el análisis de sensibilidad, retirar una a una las $9$ observaciones más influyentes produce variaciones máximas de $hat(beta)$ entre $0.0202$ y $0.0972$ (cambios de $2.00\%$ a $10.21\%$ en el HR), salvo la observación $756$ ($0.8306$; $129.48\%$ en el HR de 81–85), atribuible a que ese tramo contiene solo $2$ registros. Respecto a los residuales de Cox-Snell ($n = 1","000$, $max r_C = 5.149$), el riesgo acumulado empírico de Nelson-Aalen sigue muy de cerca la recta teórica $y = x$ (error absoluto medio $= 0.0163$ para $r_C <= 3.0$; el recuadro muestra $r_C <= 3.5$, cubriendo el $99.30\%$ de la muestra), sin evidencia visual de falta de ajuste global. Este diagnóstico descriptivo complementa la prueba de Schoenfeld y la concordancia moderada ($0.627$).

#figure(
  grid(
    columns: 2,
    gutter: 8pt,
    image("images/validacion/influencia_dfbetas.png", width: 100%),
    image("images/validacion/cox_snell.png", width: 100%),
  ),
  caption: [Influencia estandarizada (DFBETAS frente a las cotas $plus.minus 1$, izquierda) y bondad de ajuste global mediante residuales de Cox-Snell frente a $y = x$ para $r_C <= 3.5$ (derecha).],
) <fig:inf-cs>

= Interpretación

== Interpretación sobre la función de riesgo

A partir de la @eq:cox, todas las interpretaciones se realizan manteniendo constantes las demás covariables. Cada razón de riesgo $"HR" = exp(hat(beta)_j)$ compara riesgos instantáneos de fallecimiento $h(t | bold(X))$ frente a la categoría de referencia; los porcentajes reportados corresponden a cambios relativos en el riesgo instantáneo y no a cambios directos en puntos porcentuales sobre la probabilidad de fallecimiento.

Respecto a la edad de emisión (factor globalmente significativo en presencia de las demás covariables, $p = 1.08 times 10^(-12)$), frente al grupo base 60–65 el riesgo instantáneo estimado es $1.4344$ veces en 66–70 años (incremento relativo de $43.44\%$), $3.1906$ veces en 71–75 años ($+219.06\%$), $1.7364$ veces en 76–80 años ($+73.64\%$) y $2.5210$ veces en 81–85 años ($+152.10\%$). El patrón no monótono entre 71–75 y 76–80 respalda conservar la codificación quinquenal, aunque las estimaciones en 76–80 ($n = 24$) y 81–85 ($n = 2$) presentan menor precisión muestral y deben interpretarse con cautela.

En las demás características, manteniendo fijas las otras covariables, las mujeres tienen un riesgo instantáneo de fallecimiento estimado $0.6931$ veces el de los hombres (reducción relativa de $30.69\%$, IC $95\%$: $[0.5889, 0.8157]$). En condición de fumador, los asegurados fumadores presentan un riesgo instantáneo $1.6453$ veces el de los no fumadores (incremento relativo de $64.53\%$, IC $95\%$: $[1.2357, 2.1907]$), mientras que la categoría desconocido registra $1.0824$ veces ($+8.24\%$). En tipo de producto, frente al seguro temporal, los planes de vida entera tienen un riesgo instantáneo $0.2687$ veces (reducción relativa de $73.13\%$) y la categoría otro $0.4809$ veces ($-51.91\%$), en tanto que vida universal registra $1.3168$ veces ($+31.68\%$); una posible explicación de la menor mortalidad en planes permanentes, no verificable con estos datos, es una suscripción médica más estricta o autoselección favorable.

== Comparación de subpoblaciones

Se contrastan tres subpoblaciones definidas con las covariables del modelo final (@tbl:subpoblaciones y @fig:subpoblaciones): el Perfil A de bajo riesgo (60–65 años, femenino, no fumador, vida entera), el Perfil B de referencia (60–65 años, masculino, no fumador, temporal) y el Perfil C de alto riesgo (71–75 años, masculino, fumador, temporal).

#tabla(
  caption: [Riesgo relativo, mediana estimada (meses) y probabilidades de supervivencia $hat(S)(t | bold(X))$ por subpoblación.],
  columns: (0.95fr, 0.68fr, 0.65fr, 0.84fr, 1.68fr, 0.62fr, 0.62fr, 0.84fr, 0.84fr),
  align: (left, right, right, right, center, right, right, right, right),
  [*Perfil*], [*$hat(bold(beta))^top bold(X)$*], [*HR*], [*Var.*], [*Mediana [IC $95\%$]*], [*$hat(S)(6)$*], [*$hat(S)(12)$*], [*$hat(S)(24)$*], [*$hat(S)(36)$*],
  [A (Bajo)], [$-1.6808$], [$0.1862$], [$-81.38\%$], [$34.33$ $[27.00, 49.20]$], [$0.9505$], [$0.8696$], [$0.6607$], [$0.4788$],
  [B (Ref.)], [$0.0000$], [$1.0000$], [$0.00\%$], [$11.36$ $[10.33, 12.70]$], [$0.7614$], [$0.4721$], [$0.1080$], [$0.0192$],
  [C (Alto)], [$1.6581$], [$5.2496$], [$+424.96\%$], [$3.72$ $[3.06, 5.26]$], [$0.2391$], [$0.0195$], [#box[$< 0.0001$]], [#box[$< 0.0001$]],
) <tbl:subpoblaciones>

#imagen(
  image("images/interpretacion/supervivencia_subpoblaciones.png", width: 59%),
  caption: [Funciones de supervivencia estimadas $hat(S)(t | bold(X))$ y medianas de vida por subpoblación.],
) <fig:subpoblaciones>

En términos de riesgo instantáneo, el Perfil A presenta un riesgo estimado $0.1862$ veces el de B ($-81.38\%$) y el Perfil C registra $5.2496$ veces el de B ($+424.96\%$); entre extremos, $hat(bold(beta))^top (bold(X)_C - bold(X)_A) = 1.6581 - (-1.6808) = 3.3389$, por lo que $"HR"_(C "vs" A) = exp(3.3389) = 28.19$ ($"HR"_(B "vs" A) = 5.37$). Como $h_C (t) > h_B (t) > h_A (t)$ para todo $t > 0$ y $S(t) = exp[-H(t)]$, un mayor riesgo instantáneo produce un mayor riesgo acumulado y una menor supervivencia en todo instante ($S_C (t) < S_B (t) < S_A (t)$): la probabilidad de fallecer después de cualquier tiempo $t > 0$ es mayor para A que para B y C. Así, la mediana de A ($34.33$ meses) es $9.23$ veces la de C ($3.72$; $11.36$ en B); al primer año, $hat(S)(12)$ cae de $86.96\%$ en A a $47.21\%$ en B y $1.95\%$ en C (brecha de $85.01$ pp), a dos años a $66.07\%$, $10.80\%$ y $< 0.01\%$, y a tres años a $47.88\%$, $1.92\%$ y $< 0.01\%$.

= Conclusiones

El análisis de $1","000$ pólizas de adultos mayores ($801$ fallecimientos y $199$ censuras; mediana global Kaplan-Meier de $14.54$ meses) mostró diferencias poblacionales significativas en la supervivencia según el tipo de producto, la edad de emisión y el género en el análisis exploratorio, mientras que la condición de fumador no resultó significativa de manera marginal ($p = 0.0614$). Mediante el algoritmo de Collett ($alpha = 0.10$) basado en pruebas de razón de verosimilitudes, las cuatro covariables resultaron significativas tanto individualmente como en presencia de las demás (incluida la condición de fumador, $p = 0.0056$), y ninguna interacción de dos vías mejoró el modelo ($p >= 0.2073$), por lo que se retuvo el modelo aditivo completo.

Los diagnósticos de validación respaldan la especificación del modelo: la prueba de Grambsch-Therneau no rechaza el supuesto de riesgos proporcionales ($p = 0.56$), los residuales de devianza y martingala no revelan atípicos extremos, ningún valor DFBETAS supera $plus.minus 1$ ($[-0.5096, 0.3886]$) y los residuales de Cox-Snell se alinean con $y = x$ (error absoluto medio $= 0.0163$). Actuarialmente, la combinación de características de suscripción genera diferencias decisivas en mortalidad y supervivencia ($"HR"_(C "vs" A) = 28.19$; supervivencia anual de $86.96\%$ frente a $1.95\%$), información clave para tarificación y reservas. Como limitaciones, el modelo presenta discriminación moderada (concordancia de $0.627$), los efectos estimados son asociativos y no causales, no existen registros en 86+, el tramo 81–85 solo agrupa $2$ pólizas y el análisis pondera por pólizas y no por suma asegurada.
