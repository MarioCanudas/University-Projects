#import "@local/uady-template:0.1.0": *

#show: tarea.with(
  titulo: "Análisis Discriminante",
  autor: "Mario Canudas",
  curso: "Métodos Multivariados",
  universidad: "Universidad Autónoma de Yucatán",
  facultad: "Facultad de Matemáticas",
  logo: logo-uady,
)

= Reporte de resultados del análisis discriminante

== 1. Análisis descriptivo

La base contiene 300 pólizas de seguros de automóviles y la variable respuesta *Nivel Riesgo* presenta tres categorías: 136 pólizas de riesgo *Bajo*, 101 de riesgo *Medio* y 63 de riesgo *Alto*. Las variables cuantitativas consideradas fueron Edad Asegurado, Años de licencia, Valor del vehículo, Siniestros en los últimos tres años, Kilometraje anual, Puntaje crediticio, Deducible expresado como proporción y Prima anual.

Antes del modelado, la variable Deducible Porcentaje se dividió entre 100. Los promedios generales son: edad de 35.30 años, 16.36 años de licencia, vehículo valuado en 331,050.52 MXN, 0.7367 siniestros, 16,877.23 km al año, puntaje crediticio de 684.04, deducible de 9.50% y prima anual de 20,750.03 MXN.

=== Estadísticas por nivel de riesgo

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  [Variable], [Grupo], [Media], [Desv. est.], [Mediana],

  [Años de licencia], [Bajo], [22.8309], [7.9578], [23],
  [], [Medio], [13.3861], [8.1559], [13],
  [], [Alto], [7.1746], [5.2102], [8],

  [Valor vehículo], [Bajo], [280,567.70], [50,918.64], [284,363.02],
  [], [Medio], [347,512.63], [83,030.05], [347,561.31],
  [], [Alto], [413,637.67], [123,032.13], [424,634.75],

  [Siniestros], [Bajo], [0.0735], [0.2620], [0],
  [], [Medio], [0.6931], [0.6891], [1],
  [], [Alto], [2.2381], [0.9108], [2],

  [Kilometraje anual], [Bajo], [11,202.93], [2,847.90], [10,978.50],
  [], [Medio], [18,149.23], [3,895.46], [18,445],
  [], [Alto], [27,087.29], [5,531.93], [26,951],

  [Puntaje crediticio], [Bajo], [751.10], [38.86], [753],
  [], [Medio], [662.08], [45.67], [662],
  [], [Alto], [574.51], [42.05], [573],

  [Deducible], [Bajo], [0.0643], [0.0227], [0.05],
  [], [Medio], [0.0970], [0.0352], [0.10],
  [], [Alto], [0.1579], [0.0362], [0.15],

  [Prima anual], [Bajo], [11,522.00], [2,294.96], [11,494.50],
  [], [Medio], [21,437.80], [5,544.90], [21,066.61],
  [], [Alto], [39,568.25], [12,420.66], [39,866.77],
)

Las variables presentan diferencias claras entre los grupos. El riesgo *Alto* se caracteriza por menor experiencia de conducción, mayor valor del vehículo, más siniestros, mayor kilometraje, menor puntaje crediticio, deducibles más altos y primas mayores. Los perfiles son progresivos y permiten distinguir visualmente las categorías.

#figure(
  image("graficas/boxplots_descriptivos.png", width: 78%),
  caption: [Distribución de las variables por nivel de riesgo],
)

#figure(
  image("graficas/matriz_correlaciones.png", width: 72%),
  caption: [Matriz de correlaciones entre las variables cuantitativas],
)

== 2. Tratamiento de la multicolinealidad

La correlación entre Edad Asegurado y Años Licencia fue $rho = 0.995539$, prácticamente igual a una relación lineal perfecta. Dentro de los grupos, los coeficientes fueron 0.991424 para Bajo, 0.995508 para Medio y 1.000000 para Alto.

Esta elevada redundancia puede causar multicolinealidad, dificultad para invertir las matrices de covarianza y coeficientes poco interpretables. Por ello, se excluyó Edad Asegurado y se conservó Años Licencia, por representar directamente la experiencia del conductor.

El conjunto final utilizado en los modelos contiene siete variables:

- Años Licencia.
- Valor Vehículo MXN.
- Siniestros Ultimos 3 Añios.
- Kilometraje Anual.
- Puntaje Crediticio.
- Deducible Porcentaje.
- Prima Anual MXN.

== 3. Verificación de supuestos

=== 3.1. Normalidad multivariada

Se aplicó la prueba de Henze-Zirkler por categoría. Para cada grupo se contrastó la hipótesis de normalidad multivariada con $alpha = 0.05$.

#table(
  columns: (auto, auto, auto, auto),
  align: (left, right, right, center),
  [Riesgo], [Estadístico HZ], [Valor $p$], [Conclusión],
  [Bajo], [1.384393], [8.6072e-50], [No normal],
  [Medio], [1.038744], [0.000548], [No normal],
  [Alto], [252.000000], [0.000000], [No normal],
)

Los tres valores p son menores a 0.05. Por tanto, se rechaza la normalidad multivariada en los tres grupos. Los resultados de LDA y QDA deben interpretarse principalmente como procedimientos de clasificación y no bajo el cumplimiento perfecto de los supuestos clásicos.

=== 3.2. Igualdad de matrices de covarianza

La prueba M de Box obtuvo un estadístico chi-cuadrado de 652.0524 con 56 grados de libertad y un valor p de $1.848684e-102$. Se rechaza la igualdad de las matrices de covarianza entre los niveles de riesgo.

Como comprobación adicional se utilizó Monte Carlo con 5,000 permutaciones. El estadístico observado fue 677.163876 y el valor p Monte Carlo fue 0.000200. Esta prueba confirma el resultado de la prueba tradicional.

Así, los datos muestran estructuras de covarianza distintas. Esta conclusión justifica comparar LDA, que supone una covarianza común, contra QDA, que permite una matriz propia para cada categoría.

== 4. Estandarización de las variables

Las variables se estandarizaron mediante $z_(i j) = (x_(i j) - mu_j) / sigma_j$. En la validación cruzada, la media y la desviación de cada variable se calcularon únicamente con las observaciones de entrenamiento de cada partición. De este modo, se evita filtrar información de las observaciones reservadas para evaluación.

La estandarización hace comparables variables expresadas en unidades distintas, como años, kilómetros, puntaje crediticio y pesos mexicanos.

== 5. Análisis discriminante lineal

El modelo LDA supone una distribución normal multivariada dentro de los grupos y una matriz de covarianza común $Sigma$. Para cada categoría $g$ utiliza la función:

$ delta_g(x) = x^' Sigma^(-1) mu_g - 1/2 mu_g^' Sigma^(-1) mu_g + log(pi_g) $

La observación se asigna al grupo con mayor valor de $delta_g(x)$. Las fronteras generadas por LDA son lineales.

== 6. Análisis discriminante cuadrático

QDA permite una matriz de covarianza distinta $Sigma_g$ para cada nivel de riesgo:

$ delta_g(x) = -1/2 log(abs(Sigma_g)) - 1/2 (x-mu_g)^' Sigma_g^(-1) (x-mu_g) + log(pi_g) $

Por permitir matrices independientes, QDA puede producir fronteras cuadráticas y adaptarse mejor a diferencias reales en la dispersión de los grupos.

== 7. Validación cruzada y predicciones fuera de muestra

Se utilizó validación cruzada estratificada de diez particiones. En cada iteración, nueve particiones sirvieron para entrenar y una para evaluar. Esta división conservó aproximadamente la proporción de las categorías Bajo, Medio y Alto y la mezcla fue reproducible mediante `random_state=42`.

Las predicciones se generaron con `cross_val_predict`, por lo que cada observación fue evaluada por un modelo que no fue entrenado con ella. Estas predicciones fuera de muestra se denominaron out-of-fold.

#table(
  columns: (auto, auto, auto),
  align: (left, left, left),
  [Observación], [Riesgo original], [LDA / QDA],
  [1], [Bajo], [Bajo / Bajo],
  [2], [Alto], [Alto / Alto],
  [3], [Medio], [Medio / Medio],
  [4], [Medio], [Bajo / Medio],
  [5], [Bajo], [Bajo / Bajo],
  [12], [Alto], [Alto / Alto],
  [13], [Alto], [Medio / Alto],
)

Las predicciones muestran que QDA reproduce exactamente las categorías originales, mientras que LDA presenta únicamente cuatro errores menores en el conjunto out-of-fold.

== 8. Evaluación de la clasificación

Las matrices de confusión se presentan a continuación. Las filas corresponden a las categorías reales y las columnas a las predichas.

#figure(
  image("graficas/matrices_confusion.png", width: 82%),
  caption: [Matrices de confusión out-of-fold de LDA y QDA],
)

Para LDA, las 136 observaciones Bajo fueron correctamente clasificadas. En el grupo Medio hubo 98 aciertos y tres asignaciones erróneas a Bajo. En el grupo Alto hubo 62 aciertos y una asignación errónea a Medio.

#table(
  columns: (auto, auto, auto, auto, auto),
  align: (left, right, right, right, right),
  [Modelo], [Categoría], [Precisión], [Recall], [F1],
  [LDA], [Bajo], [0.978417], [1.000000], [0.989091],
  [], [Medio], [0.989899], [0.970297], [0.980000],
  [], [Alto], [1.000000], [0.984127], [0.992000],
  [QDA], [Bajo], [1.000000], [1.000000], [1.000000],
  [], [Medio], [1.000000], [1.000000], [1.000000],
  [], [Alto], [1.000000], [1.000000], [1.000000],
)

Las métricas globales fueron:

#table(
  columns: (auto, auto, auto, auto),
  align: (left, right, right, right),
  [Modelo], [Accuracy], [F1 macro], [F1 ponderado],
  [LDA], [0.986667], [0.987030], [0.986641],
  [QDA], [1.000000], [1.000000], [1.000000],
)

Por tanto, QDA obtuvo clasificación perfecta en la validación cruzada y LDA alcanzó una exactitud de 98.67%. Ambos modelos muestran una capacidad muy alta para reproducir las categorías originalmente asignadas.

= Conclusión

El análisis exploratorio encontró perfiles estadísticos diferenciados entre los tres niveles de riesgo. Se detectó multicolinealidad casi perfecta entre Edad Asegurado y Años Licencia, por lo que se excluyó la primera variable. La prueba de normalidad fue rechazada en todos los grupos y la prueba M de Box indicó covarianzas diferentes.

Se ajustaron LDA y QDA con las siete variables finales y estandarización interna a cada partición de validación cruzada. Las predicciones out-of-fold indican que ambos modelos representan adecuadamente las categorías originales, con exactitud de 98.67% para LDA y 100% para QDA.

Estos resultados prueban consistencia estadística, pero no validación actuarial definitiva. Para comprobar que el nivel de riesgo representa el riesgo real de siniestralidad, sería necesario contrastarlo con frecuencia y severidad observadas de reclamaciones, así como con el comportamiento posterior de las pólizas.
