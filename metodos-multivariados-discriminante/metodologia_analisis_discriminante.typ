#import "@local/uady-template:0.1.0": *

#show: tarea.with(
  titulo: "Tarea 1",
  autor: "Mario Canudas",
  curso: "Matemáticas Actuariales I",
  universidad: "Universidad Autónoma de Yucatán",
  facultad: "Facultad de Matemáticas",
  logo: logo-uady,
)

= Metodología del análisis discriminante

== Entorno de trabajo y preparación de los datos

El análisis se desarrolló en Python, dentro de un entorno de trabajo orientado al análisis estadístico y al aprendizaje automático. Se utilizaron herramientas para la manipulación de datos, el cálculo numérico, la elaboración de gráficos, la aplicación de pruebas multivariadas y la construcción de modelos de clasificación. Los resultados presentados en este reporte se obtuvieron a partir de la ejecución del notebook *ADA4_Analisis_Discriminante*.

La base de datos contiene información de pólizas de seguros de automóviles. La variable respuesta es *Nivel Riesgo*, con tres categorías: *Bajo*, *Medio* y *Alto*. Las variables explicativas utilizadas en el análisis fueron:

- Años de licencia.
- Valor del vehículo.
- Número de siniestros durante los últimos tres años.
- Kilometraje anual.
- Puntaje crediticio.
- Deducible expresado como proporción.
- Prima anual.

La variable de deducible se transformó de porcentaje a proporción dividiéndola entre 100. Esta transformación no modifica el orden de las observaciones, pero permite trabajar con una escala numérica más adecuada.

== Análisis exploratorio

Como primera etapa se calcularon medidas descriptivas para cada nivel de riesgo. Se obtuvieron la media, desviación estándar, mínimo, mediana y máximo de las variables explicativas. El objetivo fue identificar diferencias en la posición y dispersión de las variables entre los grupos.

También se elaboraron diagramas de caja para comparar visualmente la distribución de cada variable entre las categorías de riesgo. Estos gráficos permiten observar diferencias entre grupos, dispersión y posibles valores atípicos.

Posteriormente se calculó la matriz de correlaciones entre las variables cuantitativas. La correlación lineal entre dos variables $X_j$ y $X_k$ se expresa como

$ rho_(j,k) = (sum_i (x_(i j) - bar(x)_j)(x_(i k) - bar(x)_k)) / (sqrt(sum_i (x_(i j) - bar(x)_j)^2) sqrt(sum_i (x_(i k) - bar(x)_k)^2)) $.

Esta matriz permite detectar relaciones lineales fuertes que puedan producir redundancia o problemas de multicolinealidad.

== Tratamiento de la multicolinealidad

Se identificó una correlación muy elevada entre *Edad del asegurado* y *Años de licencia*. Debido a que el análisis discriminante utiliza matrices de covarianza y requiere operaciones de inversión matricial, incluir simultáneamente ambas variables podría generar inestabilidad numérica y dificultar la interpretación de los resultados.

Por esta razón, se excluyó la edad del asegurado y se conservó el número de años de licencia. Esta decisión reduce la redundancia sin eliminar la información relacionada con la experiencia del conductor.

== Verificación de supuestos

=== Normalidad multivariada

La normalidad multivariada se evaluó por separado dentro de cada categoría de riesgo mediante la prueba de Henze-Zirkler. La hipótesis nula establece que las observaciones de cada grupo provienen de una distribución normal multivariada.

Este supuesto es relevante porque los modelos discriminantes se formulan bajo una distribución conjunta de las variables explicativas dentro de cada grupo. De acuerdo con los resultados obtenidos, la normalidad multivariada no se cumple en los grupos analizados. Por lo tanto, los resultados se interpretan principalmente desde el punto de vista de la clasificación y no como una aplicación bajo cumplimiento exacto de los supuestos clásicos.

=== Igualdad de matrices de covarianza

La igualdad de las matrices de covarianza se evaluó mediante la prueba M de Box. Si $S_g$ representa la matriz de covarianza del grupo $g$, la prueba contrasta si

$ Sigma_1 = Sigma_2 = dots = Sigma_G $.

También se calculó una versión mediante permutaciones Monte Carlo. En este procedimiento se obtuvo el estadístico observado y se generó una distribución de referencia mediante la reasignación aleatoria de las observaciones, conservando el tamaño de cada grupo. El valor p se calculó como la proporción de estadísticos simulados que resultaron tan extremos como el observado.

Los resultados indican que no se cumple la igualdad de las matrices de covarianza. Este resultado es importante para justificar la evaluación de dos modelos: LDA, que supone una matriz de covarianza común, y QDA, que permite una matriz diferente para cada grupo.

== Estandarización de las variables

Antes de ajustar los modelos, cada variable explicativa se estandarizó dentro de cada partición de validación cruzada. Para una observación $x_(i j)$ de la variable $j$, la transformación es

$ z_(i j) = (x_(i j) - mu_j) / sigma_j $,

 donde $mu_j$ y $sigma_j$ representan, respectivamente, la media y la desviación estándar calculadas con las observaciones de entrenamiento de la partición correspondiente.

La estandarización evita que las diferencias de unidades o escalas dominen la clasificación. Al realizarla dentro de cada partición, se evita utilizar información de las observaciones reservadas para evaluación.

== Análisis discriminante lineal

El análisis discriminante lineal supone que las observaciones de cada grupo siguen una distribución normal multivariada y que todos los grupos comparten una misma matriz de covarianza $Sigma$. Para una categoría $g$, la función discriminante puede expresarse como

$ delta_g(x) = x' Sigma^(-1) mu_g - 1/2 mu_g' Sigma^(-1) mu_g + log(pi_g) $,

 donde $mu_g$ es el vector de medias del grupo, $pi_g$ es la probabilidad previa del grupo y $Sigma$ es la matriz de covarianza agrupada.

La observación se asigna al grupo que maximiza la función discriminante:

$ hat(g)(x) = arg max_g delta_g(x) $.

Debido a que las funciones discriminantes son lineales en $x$, las fronteras de clasificación entre grupos son hiperplanos. Por ello, el modelo se denomina análisis discriminante lineal.

== Análisis discriminante cuadrático

El análisis discriminante cuadrático permite que cada categoría tenga su propia matriz de covarianza $Sigma_g$. Su función discriminante es

$ delta_g(x) = -1/2 log(abs(Sigma_g)) - 1/2 (x - mu_g)' Sigma_g^(-1) (x - mu_g) + log(pi_g) $.

La asignación se realiza nuevamente seleccionando el grupo con mayor valor de $delta_g(x)$. Al no imponer una matriz de covarianza común, las fronteras entre categorías pueden ser curvas o cuadráticas.

La diferencia central entre ambos modelos es, por tanto, la estructura de covarianza. LDA utiliza una matriz común para todos los grupos, mientras que QDA estima una matriz específica para cada uno. Dado que la prueba de M de Box rechazó la igualdad de covarianzas, resulta pertinente analizar el desempeño de ambos métodos.

== Validación cruzada y predicciones fuera de muestra

El desempeño de los modelos se evaluó mediante validación cruzada estratificada de diez particiones. La base se dividió en diez subconjuntos procurando conservar en cada uno una proporción similar de las categorías *Bajo*, *Medio* y *Alto*.

En cada iteración, nueve particiones se utilizaron para ajustar el modelo y la partición restante se utilizó para evaluar sus predicciones. El procedimiento se repitió hasta que cada observación fue evaluada una vez fuera de la muestra utilizada para su ajuste.

Las predicciones obtenidas de esta manera se denominan predicciones *out-of-fold*. Si $y_i$ representa la categoría observada y $hat(y)_i$ la predicción generada por un modelo que no utilizó la observación $i$ durante su ajuste, entonces el conjunto

$ {(y_i, hat(y)_i)}_(i=1)^n $

permite evaluar el desempeño del modelo sin depender de una única división de la base. En el notebook se generaron predicciones out-of-fold para LDA y QDA, y estas predicciones se utilizaron en todas las evaluaciones posteriores.

== Evaluación de la clasificación

Se construyeron matrices de confusión para los dos modelos. En ellas, las filas representan la categoría real y las columnas la categoría predicha. La diagonal contiene las clasificaciones correctas, mientras que los elementos fuera de la diagonal representan errores de asignación.

A partir de las matrices de confusión se obtuvieron las métricas por categoría. Si $"VP"_g$, $"FP"_g$ y $"FN"_g$ representan, respectivamente, los verdaderos positivos, falsos positivos y falsos negativos de la categoría $g$, entonces

$ "precision"_g = "VP"_g / ("VP"_g + "FP"_g) $,

$ "recall"_g = "VP"_g / ("VP"_g + "FN"_g) $,

$ "F1"_g = 2 ("precision"_g "recall"_g) / ("precision"_g + "recall"_g) $.

La exactitud global se calculó como

$ "Accuracy" = (sum_g "VP"_g) / n $,

 donde $n$ es el número total de observaciones.

También se calcularon el F1 macro y el F1 ponderado. El F1 macro corresponde al promedio simple de los valores $"F1"_g$, mientras que el F1 ponderado asigna a cada categoría un peso proporcional a su número de observaciones.

Todas estas métricas se calcularon utilizando las predicciones out-of-fold. Por tanto, cada observación fue comparada con una predicción generada por un modelo que no fue ajustado con ella.

== Interpretación metodológica

El procedimiento permite determinar qué tan consistentemente las variables observadas reproducen las categorías de riesgo asignadas originalmente. Una exactitud elevada y valores altos de F1 indican que los grupos presentan perfiles estadísticamente diferenciados en el espacio de variables considerado.

Sin embargo, una buena clasificación no demuestra por sí misma que las categorías representen correctamente el riesgo actuarial real. El análisis evalúa la consistencia de la clasificación con respecto a las variables disponibles, pero no valida directamente la ocurrencia futura de siniestros ni su costo.

Una validación actuarial adicional requeriría contrastar las categorías de riesgo con información observada sobre frecuencia de siniestros, severidad de las reclamaciones y comportamiento posterior de las pólizas.

== Síntesis del procedimiento

En resumen, la metodología siguió las siguientes etapas:

+ Revisión y transformación de la base de datos.
+ Análisis descriptivo y visual de las variables por nivel de riesgo.
+ Identificación y tratamiento de la multicolinealidad.
+ Evaluación de la normalidad multivariada.
+ Evaluación de la igualdad de matrices de covarianza.
+ Estandarización de las variables dentro de la validación cruzada.
+ Ajuste de los modelos LDA y QDA.
+ Generación de predicciones out-of-fold mediante diez particiones estratificadas.
+ Construcción de matrices de confusión y cálculo de métricas de clasificación.
+ Interpretación de la consistencia estadística de las categorías de riesgo.

Los resultados numéricos, gráficos y tablas incluidos en el reporte provienen de la ejecución de estas etapas en el notebook de Python correspondiente.
