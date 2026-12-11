#import "@local/uady-template:0.2.0": *

#set text(lang: "es", region: "mx")

#show: reporte.with(
  titulo: "Predicción de la prima anual de seguros mediante modelos de regresión lineal",
  titulo-corto: "Predicción de la prima anual",
  subtitulo: "Análisis exploratorio, selección de variables y regularización (Ridge y Lasso)",
  fecha: "11 de Diciembre del 2026",
  autor: (
    "Bennetts Garcia Emiliano Alejandro",
    "Canudas Zertuche Mario Alexis",
  ),
  curso: "Métodos multivariados para la modelación y predicción",
  curso-corto: "Métodos multivariados",
  profesor: "Dr. Jorge Armando Argaez Sosa",
  universidad: "Universidad Autónoma de Yucatán",
  facultad: "Facultad de Matemáticas",
  logo: logo-uady,
)

= Introducción

En el sector asegurador, la correcta tarificación de una póliza automotriz es un elemento central para garantizar la solvencia técnica de la compañía y, al mismo tiempo, ofrecer precios competitivos y justos para los clientes. Determinar la prima anual requiere comprender cómo se combinan las características del conductor, el valor económico del vehículo, su nivel de uso y el perfil de riesgo actuarial.

El presente reporte documenta el proceso completo de análisis y modelación predictiva aplicado a una base de datos histórica de pólizas de seguro automotriz. Para ello, se parte de una exploración detallada del comportamiento estadístico de las variables y sus relaciones, para posteriormente construir, validar y comparar distintos modelos de regresión lineal que permitan estimar el costo anual de la póliza con un equilibrio adecuado entre precisión predictiva e interpretabilidad.

Los objetivos que guían este estudio son los siguientes:

- Objetivo general: Diseñar, evaluar y seleccionar un modelo de regresión lineal capaz de predecir la prima anual de seguros automotrices (`Prima Anual MXN`) a partir de información histórica de los asegurados y sus vehículos.
- Objetivos específicos:
  + Caracterizar la distribución, relaciones, estructura de agrupamiento y presencia de posibles valores atípicos en las variables de la cartera mediante un análisis exploratorio multivariado.
  + Preparar adecuadamente los datos para la modelación preservando la interpretabilidad directa de cada predictor.
  + Ajustar y comparar modelos de regresión lineal ordinaria (OLS completo y con selección de variables), regresión Ridge ($L_2$) y regresión Lasso ($L_1$) bajo un esquema uniforme de validación cruzada.
  + Evaluar el desempeño y la parsimonia de los modelos mediante métricas de error predictivo y criterios de información (AIC y BIC), interpretando finalmente el efecto de cada variable en el modelo seleccionado.

== Descripción de la base de datos

La base de datos analizada (`Base_Datos_Polizas_ProyFin.xlsx`) reúne registros históricos de 237 asegurados sin valores faltantes, organizados en 6 variables: cinco de naturaleza numérica continua y una variable categórica que clasifica el perfil actuarial de riesgo del cliente. En la @tab:variables se detalla el tipo, el rol asignado en la modelación y la descripción de cada variable.

#tabla(
  caption: [Descripción de las variables de la base de datos histórica de pólizas automotrices.],
  columns: (1.5fr, 1.1fr, 1.1fr, 2.3fr),
  [Variable], [Tipo], [Rol en el modelo], [Descripción],
  [`Edad Asegurado`], [Numérica continua], [Predictora], [Edad del conductor principal en años cumplidos.],
  [`Valor Vehículo MXN`], [Numérica continua], [Predictora], [Suma asegurada o valor comercial del vehículo en pesos mexicanos.],
  [`Kilometraje Anual`], [Numérica continua], [Predictora], [Recorrido promedio anual estimado del vehículo en kilómetros.],
  [`Puntaje Crediticio`], [Numérica continua], [Predictora], [Score de comportamiento financiero utilizado en suscripción actuarial.],
  [`Nivel Riesgo`], [Categórica], [Predictora], [Clasificación actuarial del asegurado (`Bajo`, `Medio`).],
  [`Prima Anual MXN`], [Numérica continua], [Objetivo ($Y$)], [Costo anual de la póliza cobrada al asegurado en pesos mexicanos.],
) <tab:variables>

= Metodología

Todo el flujo de trabajo (desde la carga y exploración de los datos hasta el entrenamiento, validación y comparación de los modelos) se implementó en Python dentro de un cuaderno interactivo de Jupyter, lo que permite documentar cada paso y asegurar la reproducibilidad de los resultados. En la @tab:librerias se resumen las librerías principales empleadas y su función en el proyecto.

#tabla(
  caption: [Librerías principales de Python utilizadas para el análisis y modelación.],
  columns: (1.1fr, 2.5fr, 1.5fr),
  [Librería], [Uso principal en el estudio], [Documentación oficial],
  [`pandas`], [Carga del archivo CSV, manipulación tabular, resúmenes descriptivos y construcción de tablas comparativas en `DataFrame`.], [#link("https://pandas.pydata.org/docs/")[pandas.pydata.org]],
  [`NumPy`], [Operaciones vectorizadas, álgebra lineal auxiliar, cálculo de criterios de información y generación de mallas de hiperparámetros.], [#link("https://numpy.org/doc/")[numpy.org]],
  [`SciPy`], [Pruebas y coeficientes de correlación (Pearson y punto-biserial), inferencia estadística ($t$ y valores $p$) y dendrogramas.], [#link("https://docs.scipy.org/doc/scipy/")[docs.scipy.org]],
  [`scikit-learn`], [Estandarización en `Pipeline`, clustering jerárquico, ajuste de modelos OLS, Ridge y Lasso, y validación cruzada.], [#link("https://scikit-learn.org/stable/documentation.html")[scikit-learn.org]],
  [`Matplotlib`], [Construcción y personalización de las gráficas con identidad visual uniforme, formatos monetarios y paneles comparativos.], [#link("https://matplotlib.org/stable/contents.html")[matplotlib.org]],
  [`Seaborn`], [Gráficos estadísticos de exploración: diagramas de caja, densidades suavizadas, mapas de calor y dispersión con puntos.], [#link("https://seaborn.pydata.org/")[seaborn.pydata.org]],
) <tab:librerias>

A lo largo de las subsecciones siguientes se describe tanto el procedimiento estadístico como las visualizaciones generadas en cada etapa, diseñadas para respaldar visualmente cada decisión analítica.

== Análisis exploratorio

El análisis exploratorio tiene como finalidad comprender la estructura interna de la cartera antes de ajustar cualquier modelo: conocer la composición de los grupos, evaluar la forma de las distribuciones, detectar relaciones lineales o colinealidad entre predictores y verificar la existencia de observaciones atípicas. Esta etapa se organiza en ocho apartados:

=== Proporción de categorías

Se cuantifica el número y porcentaje de asegurados pertenecientes a cada categoría de `Nivel Riesgo`. El propósito es verificar el balance de la muestra y descartar sesgos severos de representación entre los grupos presentes.

=== Diagramas de caja (Boxplots)

Se generan diagramas de caja acompañados de los puntos individuales y marcadores diferenciados para observaciones fuera de los límites del rango intercuartílico ($1.5 times "IQR"$), comparando cada variable numérica según el nivel de riesgo. Esta visualización permite inspeccionar de un vistazo la mediana, la dispersión, la asimetría y la presencia preliminar de valores atípicos.

=== Curvas de Andrews

Se construye un gráfico de curvas de Andrews utilizando las variables numéricas estandarizadas. Al transformar cada observación multivariada en una curva continua, esta herramienta facilita evaluar visualmente si los asegurados de distinto nivel de riesgo forman patrones diferenciables o si presentan traslape en el espacio conjunto de variables.

=== Gráficas de densidad

Mediante estimaciones de densidad superpuestas por nivel de riesgo, se analiza la forma continua de cada variable numérica (simetría, colas y posible multimodalidad) así como el grado de separación entre los perfiles `Bajo` y `Medio`.

=== Clustering jerárquico

Como parte de una pregunta exploratoria que surgió a lo largo del análisis (más allá de los requisitos estrictos del modelado predictivo), se incorporó un análisis de conglomerados jerárquico para indagar si, al menos de manera visual a partir de los dendrogramas, los datos sugieren la posibilidad de identificar o crear una nueva subcategoría dentro de los niveles de riesgo (por ejemplo, un perfil de riesgo aún más bajo o uno de riesgo más alto).

Para evitar circularidad, se excluyen `Nivel Riesgo` y la variable objetivo `Prima Anual MXN`, estandarizando previamente los cuatro predictores numéricos. Se generan cuatro dendrogramas combinando distintos criterios de enlace y métricas de distancia (Ward y Average con distancia euclidiana; Average y Complete con distancia Manhattan) y, adicionalmente, se evalúa la concordancia de la partición principal con las etiquetas actuales de `Nivel Riesgo` mediante el Índice de Rand Ajustado (ARI).

#nota[
  ¿Qué es el Índice de Rand Ajustado (ARI)? \
  El ARI mide qué tanto coinciden dos agrupaciones distintas de los mismos datos (en este caso, los conglomerados formados automáticamente frente a las etiquetas reales de `Nivel Riesgo`), corrigiendo la similitud que podría ocurrir simplemente por azar. Su interpretación es directa: un valor de 1 indica concordancia perfecta, un valor cercano a 0 señala que la coincidencia no supera al azar, y valores negativos reflejan una concordancia menor a la esperada aleatoriamente. En la práctica, valores altos (por encima de 0.7) evidencian que los grupos naturales de los datos reproducen fielmente la clasificación actuarial existente.
]

=== Correlación entre variables

Se elaboran dos mapas de calor con las matrices de correlación de Pearson (asociación lineal) y Spearman (asociación monotónica) entre todas las variables numéricas, incluida `Prima Anual MXN`. Adicionalmente, se calcula la correlación punto-biserial para cuantificar la relación entre los predictores numéricos y la variable binaria `Nivel Riesgo`. Este paso es clave para identificar los factores más vinculados a la prima y anticipar posibles problemas de colinealidad entre predictores.

=== Revisión de valores atípicos

Se aplica formalmente la regla de $1.5 times "IQR"$ dentro de cada nivel de riesgo para contabilizar las observaciones extremas inferiores y superiores por variable. Los resultados se resumen en un gráfico de barras horizontales con el porcentaje de atípicos y en una tabla detallada de cuartiles y límites, con el objetivo de distinguir entre variabilidad natural de la cartera y posibles anomalías de captura.

=== Diagramas de dispersión respecto a la prima anual

Finalmente, se construye una cuadrícula de diagramas de dispersión que relaciona cada predictor numérico directamente contra `Prima Anual MXN`, diferenciando por `Nivel Riesgo` e incorporando tanto rectas de tendencia por grupo como una recta global junto con el coeficiente $r$ de Pearson y $R^2$. Esta gráfica permite validar visualmente si la relación con la prima es aproximadamente lineal y observar cómo cambia el nivel de la prima entre grupos de riesgo.

== Preprocesado de datos

Antes de entrenar los modelos predictivos se aplican únicamente las transformaciones estrictamente necesarias para el cómputo y la estabilidad numérica, evitando alterar innecesariamente el significado original de las variables:

- Codificación binaria de `Nivel Riesgo`: La columna categórica de texto se transforma en una variable indicadora numérica (`0` para `Bajo` y `1` para `Medio`). Esta recodificación responde únicamente a requisitos de procesamiento computacional para que los algoritmos de regresión puedan incorporarla en la matriz de diseño.
- Criterio sobre valores atípicos: El diagnóstico basado en $1.5 times "IQR"$ se emplea con carácter exploratorio y de verificación de calidad. Siguiendo buenas prácticas actuariales, únicamente se contempla eliminar o truncar registros si corresponden a errores de captura o distorsiones graves; en ausencia de anomalías severas, se decide conservar la totalidad de las observaciones para preservar la variabilidad genuina de la cartera.
- Estandarización de predictores: Dado que las variables se miden en escalas muy distintas (por ejemplo, años de edad frente a cientos de miles de pesos en valor del vehículo), los predictores se estandarizan a media cero y desviación estándar uno mediante `StandardScaler`. Esta transformación es indispensable en Ridge y Lasso, ya que sus penalizaciones dependen directamente de la magnitud de los coeficientes, y resulta también útil para comparar la importancia relativa de las variables.

#importante[
  ¿Por qué no se aplica Análisis de Componentes Principales (PCA)? \
  Se descartó transformar los predictores mediante PCA por dos razones principales: en primer lugar, en la modelación actuarial es fundamental conservar el 100 % de interpretabilidad directa sobre cada variable original para explicar y auditar cómo influye cada factor en el cálculo de la prima; en segundo lugar, la base de datos cuenta únicamente con cinco predictores, por lo que reducir la dimensionalidad no ofrece ventajas prácticas significativas y sí sacrificaría claridad interpretativa.
]

== Validación cruzada

Para estimar de manera confiable la capacidad de generalización de cada modelo sobre pólizas no vistas durante el entrenamiento, se utiliza un esquema de validación cruzada de 10 pliegues (`KFold` con $K = 10$, barajado aleatorio y semilla fija `random_state = 42` para reproducibilidad).

En términos prácticos, el conjunto de 237 observaciones se divide en 10 subconjuntos de tamaño similar; en cada iteración el modelo se ajusta utilizando 9 pliegues y se evalúa sobre el pliegue restante. Al repetir el proceso diez veces, cada observación recibe una predicción fuera de muestra (out-of-fold, OOF), y el desempeño global se resume mediante el promedio y la desviación estándar de las métricas a lo largo de los 10 pliegues. En el caso de Ridge y Lasso, la búsqueda del hiperparámetro de regularización $alpha$ se efectúa mediante validación cruzada interna (5 pliegues) dentro de cada conjunto de entrenamiento, garantizando una evaluación libre de sesgo.

Para cada modelo se generan además gráficos diagnósticos con las predicciones OOF, con el fin de verificar visualmente la precisión del ajuste y el comportamiento homogéneo de los errores.

== Modelos de regresión lineal

Se eligió trabajar con modelos de regresión lineal principalmente por la interpretabilidad y transparencia que exige el ámbito actuarial. A diferencia de algoritmos de "caja negra", un modelo lineal permite cuantificar de manera explícita cuánto cambia la prima anual esperada ante una variación unitaria en cada predictor, facilitando la validación técnica, la comunicación con áreas de negocio y el cumplimiento regulatorio.

Para evaluar y comparar objetivamente el desempeño de los modelos se utilizan las siguientes métricas y criterios:

- Coeficiente de determinación ($R^2$) y $R^2$ ajustado: Indican la proporción de variabilidad de `Prima Anual MXN` explicada por el modelo; la versión ajustada penaliza la inclusión de predictores que no aportan poder explicativo real.
- RMSE (Raíz del Error Cuadrático Medio): Mide el error típico de predicción en pesos mexicanos (MXN), penalizando con mayor severidad los errores grandes.
- MAE (Error Absoluto Medio): Representa la desviación absoluta promedio entre la prima real y la predicha en pesos mexicanos, ofreciendo una lectura directa y menos sensible a errores extremos.
- MAPE (Error Porcentual Absoluto Medio): Expresa el error promedio en términos porcentuales respecto al valor real de la prima.
- Criterios de información AIC y BIC: Permiten comparar modelos combinando la calidad del ajuste (a través de la log-verosimilitud gaussiana $ln(hat(L))$) con una penalización por complejidad basada en los grados de libertad efectivos ($"df"$), donde valores más bajos indican un mejor equilibrio entre ajuste y simplicidad:

#formula[$ "AIC" = 2 "df" - 2 ln(hat(L)), quad "BIC" = ln(n) "df" - 2 ln(hat(L)) $]

=== Mínimos cuadrados ordinarios (OLS)

El modelo de mínimos cuadrados ordinarios sirve como punto de partida y línea base del estudio. Busca los coeficientes que minimizan directamente la suma de los errores cuadráticos entre la prima observada y la estimada, sin aplicar ninguna penalización sobre la magnitud de los parámetros.

Además de ajustar el modelo OLS completo con los cinco predictores, se incorpora un algoritmo de selección de variables. Dado que el número de predictores es reducido ($p = 5$, lo que genera únicamente $2^5 - 1 = 31$ subconjuntos posibles), se evalúan de forma exhaustiva todas las combinaciones posibles comparando $R^2$ ajustado, AIC y BIC, junto con la significancia estadística individual de cada coeficiente (valores $p$). Para ilustrar este proceso se genera una gráfica de evolución de AIC, BIC y $R^2$ ajustado en función del número de predictores, seleccionando el subconjunto más parsimonioso y estadísticamente sólido.

=== Regresión Ridge

La regresión Ridge ($L_2$) extiende a mínimos cuadrados añadiendo una penalización proporcional a la suma de los cuadrados de los coeficientes estandarizados. Computacionalmente (`scikit-learn`), el modelo resuelve el siguiente problema de optimización:

#formula[$ min_(beta_0, beta) sum_(i=1)^n (y_i - beta_0 - sum_(j=1)^p beta_j x_(i j))^2 + alpha sum_(j=1)^p beta_j^2 $]

donde $x_(i j)$ denota los predictores estandarizados y $alpha >= 0$ controla la intensidad de la penalización (sin penalizar el intercepto $beta_0$). A diferencia de OLS, donde los coeficientes pueden volverse inestables cuando existen correlaciones entre predictores, esta penalización contrae de manera continua la magnitud de los parámetros hacia cero sin llegar a anular ninguno por completo.

El efecto principal sobre el resultado final es una reducción en la varianza de las estimaciones a cambio de introducir un pequeño sesgo controlado, lo que puede mejorar la estabilidad de las predicciones fuera de muestra. Para analizar este comportamiento se grafican la trayectoria de los coeficientes estandarizados y la curva de RMSE en validación cruzada en función del parámetro $alpha$.

=== Regresión Lasso

La regresión Lasso ($L_1$) modifica la función objetivo de mínimos cuadrados agregando una penalización proporcional a la suma de los valores absolutos de los coeficientes. En su implementación computacional en `scikit-learn`, minimiza la siguiente expresión:

#formula[$ min_(beta_0, beta) 1 / (2 n) sum_(i=1)^n (y_i - beta_0 - sum_(j=1)^p beta_j x_(i j))^2 + alpha sum_(j=1)^p |beta_j| $]

donde el factor $1 / (2 n)$ normaliza el error cuadrático por el tamaño de muestra y $alpha >= 0$ regula la fuerza de la penalización $L_1$. Aunque al igual que Ridge contrae los parámetros para controlar el sobreajuste, la geometría de esta penalización permite reducir algunos coeficientes exactamente a cero conforme aumenta $alpha$.

En consecuencia, Lasso no solo regulariza el modelo, sino que también actúa como un mecanismo automático de selección de variables, produciendo modelos potencialmente más simples e interpretables. Al igual que en Ridge, se generan las gráficas de trayectoria de coeficientes y evolución del RMSE frente a $alpha$ para visualizar cómo se comportan los predictores bajo distintos niveles de penalización.

== Selección del modelo final

La elección del modelo definitivo no se basa en una sola métrica aislada, sino en una evaluación conjunta de todas las especificaciones (OLS completo, OLS con selección de variables, Ridge y Lasso) organizadas en una tabla comparativa. Se seleccionará el modelo que presente el mejor desempeño global en la validación cruzada de 10 pliegues (mayor $R^2$ y menores RMSE, MAE y MAPE) respaldado por los mejores criterios de parsimonia (menores AIC y BIC y mayor $R^2$ ajustado). Esta comparación se complementa con gráficos de distribución de las métricas en los 10 pliegues y un comparativo visual de AIC y BIC.

== Interpretación de los resultados

Una vez elegido el modelo ganador, se procede a examinar sus coeficientes tanto en escala estandarizada (para jerarquizar qué variables tienen mayor peso relativo en la explicación de la prima) como en escala original (para traducir cada parámetro en un impacto directo en pesos mexicanos sobre el costo anual de la póliza). Asimismo, se contrastan las estimaciones entre modelos mediante un gráfico comparativo de coeficientes y se revisan los residuos fuera de muestra para extraer conclusiones prácticas sobre los principales determinantes de la prima anual y las posibles limitaciones del modelo lineal.

= Resultados

En esta sección se presentan los hallazgos empíricos siguiendo exactamente el mismo orden definido en la metodología, desde la exploración descriptiva de la cartera hasta la selección e interpretación actuarial del modelo definitivo.

== Análisis exploratorio

Antes de desagregar por nivel de riesgo, la @tab:descriptivos resume el comportamiento general de las cinco variables numéricas en los 237 registros completos de la cartera. La prima anual oscila entre \$5,197.57 y \$33,903.11 MXN, con un promedio de \$15,747.72 MXN y una mediana de \$13,625.40 MXN, lo que evidencia cierta asimetría positiva asociada a pólizas de mayor valor y riesgo.

#tabla(
  caption: [Estadísticos descriptivos generales de las variables numéricas ($n = 237$).],
  columns: (1.7fr, 1fr, 1fr, 1fr, 1fr, 1fr),
  [Variable], [Media], [Desv. Est.], [Mínimo], [Mediana], [Máximo],
  [`Edad Asegurado` (años)], [37.99], [9.42], [19.00], [39.00], [62.00],
  [`Valor Vehículo MXN`], [\$309,097], [\$74,195], [\$120,000], [\$299,294], [\$534,217],
  [`Kilometraje Anual` (km)], [14,163], [4,788], [4,214], [13,375], [28,437],
  [`Puntaje Crediticio`], [713.16], [60.78], [557.00], [723.00], [838.00],
  [`Prima Anual MXN`], [\$15,748], [\$6,339], [\$5,198], [\$13,625], [\$33,903],
) <tab:descriptivos>

=== Proporción de categorías

De los 237 asegurados registrados en la base de datos, 136 corresponden al nivel de riesgo Bajo (57.38 %) y 101 al nivel de riesgo Medio (42.62 %). Esta distribución muestra un balance razonable entre ambos segmentos, sin clases minoritarias extremas que comprometan la estimación de parámetros ni la estabilidad de las particiones en validación cruzada.

=== Diagramas de caja (Boxplots)

Las figuras @fig:boxplots_perfil y @fig:boxplots_financiero muestran diferencias marcadas entre ambos perfiles de riesgo en todas las variables numéricas. En comparación con el grupo Bajo, los asegurados clasificados en riesgo Medio tienden a ser más jóvenes, aseguran vehículos de mayor valor comercial, registran un kilometraje anual considerablemente más alto y presentan puntajes crediticios más bajos. En consecuencia, su prima anual es sustancialmente superior, con un rango intercuartílico entre \$17,675 y \$25,522 MXN frente a \$10,094 y \$13,014 MXN en riesgo Bajo.

#imagen(
  image("images/analisis-exploratorio/boxplots_perfil.png", width: 96%),
  caption: [Distribución de edad, valor vehicular y kilometraje anual por nivel de riesgo, con observaciones fuera de $1.5 times "IQR"$.],
) <fig:boxplots_perfil>

#imagen(
  image("images/analisis-exploratorio/boxplots_financiero.png", width: 74%),
  caption: [Distribución del puntaje crediticio y la prima anual por nivel de riesgo.],
) <fig:boxplots_financiero>

=== Curvas de Andrews

En la @fig:andrews se observa que las curvas correspondientes a los asegurados de riesgo Bajo y riesgo Medio describen trayectorias diferenciadas a lo largo del dominio de $t$, con haces claramente separados en varias regiones y un traslape moderado únicamente en la zona de transición. Este patrón confirma que las variables estandarizadas contienen estructura multivariada consistente con la segmentación actuarial de la cartera.

#imagen(
  image("images/analisis-exploratorio/andrews.png", width: 82%),
  caption: [Curvas de Andrews de las variables numéricas estandarizadas diferenciadas por nivel de riesgo.],
) <fig:andrews>

=== Gráficas de densidad

Las estimaciones de densidad de las figuras @fig:densidad_perfil y @fig:densidad_financiero ratifican que las distribuciones dentro de cada grupo son predominantemente unimodales y suaves. Las separaciones más nítidas entre perfiles se aprecian en `Kilometraje Anual`, `Puntaje Crediticio` y `Prima Anual MXN`, mientras que `Valor Vehículo MXN` exhibe una cola derecha más extendida en el segmento de riesgo Medio, lo que explica la mayor dispersión observada en las primas más elevadas.

#imagen(
  image("images/analisis-exploratorio/densidad_perfil.png", width: 96%),
  caption: [Estimaciones de densidad de edad, valor del vehículo y kilometraje anual por nivel de riesgo.],
) <fig:densidad_perfil>

#imagen(
  image("images/analisis-exploratorio/densidad_financiero.png", width: 74%),
  caption: [Estimaciones de densidad del puntaje crediticio y la prima anual por nivel de riesgo.],
) <fig:densidad_financiero>

=== Clustering jerárquico

Los cuatro dendrogramas mostrados en las figuras @fig:clustering_euclidiana y @fig:clustering_manhattan permiten responder la pregunta exploratoria planteada respecto a la posible existencia de una nueva subcategoría de riesgo. En todas las combinaciones de enlace y distancia, la estructura del árbol se divide de forma contundente en dos grandes ramas principales, sin que aparezca una tercera rama bien separada a una altura comparable que justifique definir un nivel adicional de riesgo más bajo o más alto.

#imagen(
  image("images/analisis-exploratorio/clustering_euclidiana.png", width: 96%),
  caption: [Dendrogramas de clustering jerárquico con distancia euclidiana (enlaces Ward y Average) sobre los cuatro predictores numéricos estandarizados.],
) <fig:clustering_euclidiana>

#imagen(
  image("images/analisis-exploratorio/clustering_manhattan.png", width: 96%),
  caption: [Dendrogramas de clustering jerárquico con distancia Manhattan (enlaces Average y Complete) sobre los cuatro predictores numéricos estandarizados.],
) <fig:clustering_manhattan>

Al cuantificar la concordancia de la partición en dos conglomerados frente a las etiquetas originales (@tab:clustering), se obtienen valores altos del Índice de Rand Ajustado en las cuatro configuraciones, alcanzando un máximo de $"ARI" = 0.807$ con los criterios Average-Manhattan y Complete-Manhattan. Esto confirma que los perfiles naturales de los asegurados se corresponden estrechamente con los dos niveles de riesgo existentes y que no hay evidencia visual suficiente para subdividirlos en una tercera categoría.

#tabla(
  caption: [Concordancia entre la partición jerárquica en dos conglomerados y `Nivel Riesgo`.],
  columns: (1.2fr, 1.2fr, 0.8fr, 1fr, 1fr, 1fr, 1fr),
  [Enlace], [Distancia], [ARI], [Bajo (C0)], [Bajo (C1)], [Medio (C0)], [Medio (C1)],
  [Ward], [Euclidiana], [0.747], [12], [124], [97], [4],
  [Average], [Euclidiana], [0.762], [4], [132], [90], [11],
  [Average], [Manhattan], [0.807], [9], [127], [98], [3],
  [Complete], [Manhattan], [0.807], [2], [134], [91], [10],
) <tab:clustering>

=== Correlación entre variables

Las matrices de Pearson y Spearman (@fig:correlaciones) muestran patrones muy consistentes, lo que indica que las asociaciones principales son monotónicas y cercanas a la linealidad. La variable con mayor relación lineal directa con `Prima Anual MXN` es `Valor Vehículo MXN` ($r = 0.858$), seguida de `Kilometraje Anual` ($r = 0.580$), `Puntaje Crediticio` ($r = -0.565$) y `Edad Asegurado` ($r = -0.377$).

#imagen(
  image("images/analisis-exploratorio/correlaciones.png", width: 94%),
  caption: [Matrices de correlación de Pearson (izquierda) y Spearman (derecha) entre las variables numéricas y la prima anual.],
) <fig:correlaciones>

Por su parte, la @tab:correlaciones resume simultáneamente la correlación de cada predictor con `Prima Anual MXN` y su correlación punto-biserial con `Nivel Riesgo` (`Medio` = 1). Destaca que `Nivel Riesgo` guarda una correlación muy elevada tanto con la prima anual ($r = 0.775$) como con `Puntaje Crediticio` ($r = -0.726$) y `Kilometraje Anual` ($r = 0.719$). Esta superposición informativa anticipa que, al incorporar `Nivel Riesgo` en una regresión múltiple, parte del poder explicativo de los otros predictores puede resultar redundante.

#tabla(
  caption: [Correlación de los predictores con `Prima Anual MXN` y correlación punto-biserial con `Nivel Riesgo`.],
  columns: (2.2fr, 1.4fr, 1.6fr),
  [Predictor], [$r$ con Prima Anual MXN], [$r$ punto-biserial con Nivel Riesgo],
  [`Valor Vehículo MXN`], [$+0.858$], [$+0.447$],
  [`Nivel Riesgo` (Medio = 1)], [$+0.775$], [$+1.000$],
  [`Kilometraje Anual`], [$+0.580$], [$+0.719$],
  [`Puntaje Crediticio`], [$-0.565$], [$-0.726$],
  [`Edad Asegurado`], [$-0.377$], [$-0.527$],
) <tab:correlaciones>

=== Revisión de valores atípicos

La @fig:atipicos cuantifica el porcentaje de registros fuera de los límites $1.5 times "IQR"$ dentro de cada nivel de riesgo. Las proporciones detectadas son reducidas en todas las variables: los máximos corresponden a `Edad Asegurado` y `Valor Vehículo MXN` dentro de riesgo Bajo con apenas 2.9 % (4 observaciones en cada caso), seguidos de `Puntaje Crediticio` en riesgo Bajo (2.2 %, 3 casos) y `Kilometraje Anual` en riesgo Medio (2.0 %, 2 casos). En la variable objetivo `Prima Anual MXN` únicamente se identificó 1 registro atípico en riesgo Bajo (0.7 %) y ninguno en riesgo Medio. Al verificarse que todos estos valores son coherentes dentro de rangos comerciales y actuariales reales, se ratifica la decisión de conservar las 237 pólizas sin eliminaciones ni imputaciones artificiales.

#imagen(
  image("images/analisis-exploratorio/atipicos.png", width: 80%),
  caption: [Porcentaje de observaciones fuera de los límites $1.5 times "IQR"$ por variable y nivel de riesgo.],
) <fig:atipicos>

=== Diagramas de dispersión respecto a la prima anual

Los diagramas de dispersión de las figuras @fig:dispersion_parte1 y @fig:dispersion_parte2 confirman visualmente el supuesto de linealidad y revelan la estructura subyacente de la tarificación. `Valor Vehículo MXN` explica por sí sola 73.7 % de la varianza de la prima ($r = +0.858$) y exhibe dos bandas casi lineales claramente diferenciadas por `Nivel Riesgo`, con una pendiente ligeramente más pronunciada en el segmento Medio. En contraste, al observar `Edad Asegurado`, `Kilometraje Anual` y `Puntaje Crediticio` dentro de cada categoría de riesgo por separado, las rectas intragrupo son prácticamente horizontales, lo cual sugiere que gran parte de su correlación global con la prima proviene de su asociación previa con el nivel de riesgo.

#imagen(
  image("images/analisis-exploratorio/dispersion_parte1.png", width: 94%),
  caption: [Relación de `Edad Asegurado` y `Valor Vehículo MXN` respecto a `Prima Anual MXN`, diferenciada por nivel de riesgo.],
) <fig:dispersion_parte1>

#imagen(
  image("images/analisis-exploratorio/dispersion_parte2.png", width: 94%),
  caption: [Relación de `Kilometraje Anual` y `Puntaje Crediticio` respecto a `Prima Anual MXN`, diferenciada por nivel de riesgo.],
) <fig:dispersion_parte2>

== Modelos de regresión lineal

=== Mínimos cuadrados ordinarios (OLS)

El modelo OLS completo con los cinco predictores alcanza un desempeño sólido en validación cruzada de 10 pliegues ($R^2 = 0.9209 plus.minus 0.0193$, $"RMSE" = \$1,711.75$ MXN, $"MAE" = \$1,387.87$ MXN y $"MAPE" = 9.39\%$), con $"AIC" = 4,203.59$ y $"BIC" = 4,224.40$. Sin embargo, la tabla de inferencia (@tab:ols_completo) evidencia que, una vez incluido `Nivel Riesgo (Medio)`, tanto `Puntaje Crediticio` ($p = 0.3767$) como `Kilometraje Anual` ($p = 0.6762$) dejan de ser estadísticamente significativos, confirmando la redundancia anticipada en el análisis de correlaciones.

#tabla(
  caption: [Inferencia estadística del modelo OLS completo (5 predictores).],
  columns: (1.9fr, 1.1fr, 1.1fr, 1fr, 0.9fr, 0.9fr),
  [Término], [Coef. estand.], [Coef. original], [Error est.], [Estad. $t$], [Valor $p$],
  [Intercepto], [15,747.72], [$-7,024.64$], [2,226.66], [$-3.155$], [0.0018],
  [`Edad Asegurado`], [286.93], [30.52], [13.84], [2.206], [0.0284],
  [`Valor Vehículo MXN`], [4,047.09], [0.0547], [0.0017], [32.781], [$< 0.0001$],
  [`Kilometraje Anual`], [66.59], [0.0139], [0.0333], [0.418], [0.6762],
  [`Puntaje Crediticio`], [142.46], [2.35], [2.65], [0.886], [0.3767],
  [`Nivel Riesgo (Medio)`], [3,300.54], [6,674.26], [426.36], [15.654], [$< 0.0001$],
) <tab:ols_completo>

Al aplicar selección exhaustiva de subconjuntos sobre las 31 combinaciones posibles (@fig:ols_seleccion y @tab:ols_subsets), se observa una caída drástica de AIC y BIC al pasar de $k = 1$ a $k = 2$ predictores, alcanzando el óptimo en AIC (4,200.53) y en $R^2$ ajustado (0.9286) con $k = 3$ variables: `Edad Asegurado`, `Valor Vehículo MXN` y `Nivel Riesgo (Medio)`. Aunque el subconjunto de dos variables (`Valor Vehículo MXN` y `Nivel Riesgo`) registra un BIC marginalmente menor (4,213.57 frente a 4,214.41), el modelo de tres variables retiene un predictor estadísticamente significativo ($p = 0.0330$), maximiza $R^2$ ajustado y logra el mejor desempeño fuera de muestra ($R^2 = 0.9221$, $"RMSE" = \$1,699.09$ MXN, $"MAE" = \$1,374.34$ MXN y $"MAPE" = 9.29\%$).

#imagen(
  image("images/modelos-regresion/ols_seleccion.png", width: 96%),
  caption: [Evolución de AIC, BIC y $R^2$ ajustado para el mejor subconjunto de cada tamaño $k$ en OLS.],
) <fig:ols_seleccion>

#tabla(
  caption: [Cinco mejores subconjuntos en la selección exhaustiva de variables para OLS (ordenados por AIC).],
  columns: (0.45fr, 3.3fr, 0.75fr, 0.85fr, 0.85fr, 0.85fr),
  [$k$], [Variables incluidas], [$R^2$], [$R^2$ ajust.], [AIC], [BIC],
  [3], [`Edad Asegurado`, `Valor Vehículo MXN`, `Nivel Riesgo (Medio)`], [0.9295], [0.9286], [4,200.53], [4,214.41],
  [4], [`Edad Asegurado`, `Valor Vehículo MXN`, `Puntaje Crediticio`, `Nivel Riesgo (Medio)`], [0.9298], [0.9286], [4,201.77], [4,219.11],
  [4], [`Edad Asegurado`, `Valor Vehículo MXN`, `Kilometraje Anual`, `Nivel Riesgo (Medio)`], [0.9296], [0.9284], [4,202.39], [4,219.73],
  [2], [`Valor Vehículo MXN`, `Nivel Riesgo (Medio)`], [0.9281], [0.9275], [4,203.17], [4,213.57],
  [5], [Modelo completo (las 5 variables)], [0.9298], [0.9283], [4,203.59], [4,224.40],
) <tab:ols_subsets>

=== Regresión Ridge

Mediante validación cruzada interna se seleccionó un parámetro de regularización óptimo pequeño, $alpha = 0.4998$, que corresponde a $"df" = 5.98$ grados de libertad efectivos. En validación cruzada externa de 10 pliegues, Ridge obtuvo $R^2 = 0.9209 plus.minus 0.0193$, $"RMSE" = \$1,711.71$ MXN, $"MAE" = \$1,383.33$ MXN y $"MAPE" = 9.36\%$, con $"AIC" = 4,203.56$ y $"BIC" = 4,224.29$. Como ilustra la @fig:ridge, la curva de RMSE permanece prácticamente plana para valores reducidos de $alpha$ y se deteriora rápidamente a partir de $alpha > 10$, lo cual indica que la colinealidad presente no genera una varianza excesiva en los predictores dominantes y, por tanto, una contracción intensa perjudica el ajuste.

#imagen(
  image("images/modelos-regresion/ridge_trayectoria.png", width: 94%),
  caption: [Trayectoria de coeficientes estandarizados (izquierda) y RMSE en validación cruzada frente a $alpha$ (derecha) para Regresión Ridge.],
) <fig:ridge>

=== Regresión Lasso

Para la regresión Lasso, la validación cruzada interna eligió el límite inferior de la malla evaluada ($alpha = 0.1000$, con $"df" = 6.00$), reteniendo los cinco predictores activos y produciendo métricas prácticamente idénticas a OLS completo: $R^2 = 0.9209 plus.minus 0.0193$, $"RMSE" = \$1,711.73$ MXN, $"MAE" = \$1,387.83$ MXN, $"MAPE" = 9.39\%$, $"AIC" = 4,203.59$ y $"BIC" = 4,224.40$. No obstante, la trayectoria $L_1$ de la @fig:lasso aporta una confirmación muy valiosa: al incrementar $alpha$ hacia valores entre 40 y 130, los coeficientes de `Puntaje Crediticio`, `Kilometraje Anual` y posteriormente `Edad Asegurado` se anulan en ese orden, dejando a `Valor Vehículo MXN` y `Nivel Riesgo (Medio)` como los dos pilares estructurales de la prima.

#imagen(
  image("images/modelos-regresion/lasso_trayectoria.png", width: 94%),
  caption: [Trayectoria de coeficientes estandarizados (izquierda) y RMSE en validación cruzada frente a $alpha$ (derecha) para Regresión Lasso.],
) <fig:lasso>

== Selección del modelo final

La @tab:comparacion concentra los resultados de las cuatro especificaciones evaluadas en validación cruzada de 10 pliegues junto con sus criterios de información. Aunque los cuatro modelos explican alrededor del 92 % de la variabilidad de la prima anual, `OLS (Selección)` domina de manera simultánea en cada indicador: logra el mayor $R^2$ en validación cruzada (0.9221), el mayor $R^2$ ajustado (0.9286), los menores errores promedio ($"RMSE" = \$1,699.09$ MXN, $"MAE" = \$1,374.34$ MXN y $"MAPE" = 9.29\%$) y los valores más bajos de AIC (4,200.53) y BIC (4,214.41).

#tabla(
  caption: [Comparación consolidada de los cuatro modelos de regresión (validación cruzada de 10 pliegues, AIC y BIC).],
  columns: (1.5fr, 0.85fr, 0.85fr, 1.05fr, 1.0fr, 0.85fr, 0.65fr, 0.85fr, 0.85fr, 0.75fr),
  [Modelo], [$R^2$ (CV)], [$R^2$ ajust.], [RMSE (MXN)], [MAE (MXN)], [MAPE (%)], [df], [AIC], [BIC], [$alpha$],
  [OLS (Selección)], [0.9221], [0.9286], [\$1,699.09], [\$1,374.34], [9.29], [4.00], [4,200.53], [4,214.41], [---],
  [Ridge ($L_2$)], [0.9209], [0.9283], [\$1,711.71], [\$1,383.33], [9.36], [5.98], [4,203.56], [4,224.29], [0.4998],
  [OLS (Completo)], [0.9209], [0.9283], [\$1,711.75], [\$1,387.87], [9.39], [6.00], [4,203.59], [4,224.40], [---],
  [Lasso ($L_1$)], [0.9209], [0.9283], [\$1,711.73], [\$1,387.83], [9.39], [6.00], [4,203.59], [4,224.40], [0.1000],
) <tab:comparacion>

Las gráficas comparativas de la @fig:cv_dist y la @fig:aic_bic refuerzan esta elección: en la distribución a lo largo de los 10 pliegues, `OLS (Selección)` presenta una ligera mejora consistente en mediana y media de error, mientras que en parsimonia obtiene una ventaja aproximada de 3 puntos en AIC y casi 10 puntos en BIC frente a OLS completo, Ridge y Lasso al eliminar dos variables sin aporte significativo. Por consiguiente, se selecciona `OLS (Selección)` como modelo final.

#imagen(
  image("images/seleccion-modelo/cv_distribucion.png", width: 96%),
  caption: [Distribución de $R^2$, RMSE y MAE en los 10 pliegues de validación cruzada para los cuatro modelos (los rombos indican la media).],
) <fig:cv_dist>

#imagen(
  image("images/seleccion-modelo/aic_bic.png", width: 92%),
  caption: [Comparación de los criterios de información AIC y BIC entre las cuatro especificaciones evaluadas.],
) <fig:aic_bic>

== Interpretación de los resultados

La @tab:ols_sel_coefs presenta la estimación final del modelo ganador `OLS (Selección)`, donde todos los parámetros son estadísticamente significativos al 5 %. En escala original, la ecuación predictiva estimada para la prima anual queda expresada como:

#formula[$ hat("Prima") = -5,060.34 + 29.53 thin ("Edad") + 0.0547 thin ("Valor Vehículo") + 6,552.55 thin II_("Medio") $]

donde $II_("Medio")$ toma el valor 1 si el asegurado pertenece a riesgo Medio y 0 si pertenece a riesgo Bajo.

#tabla(
  caption: [Coeficientes e inferencia estadística del modelo final seleccionado (`OLS (Selección)`).],
  columns: (1.9fr, 1.1fr, 1.1fr, 1fr, 0.9fr, 0.9fr),
  [Término], [Coef. estand.], [Coef. original], [Error est.], [Estad. $t$], [Valor $p$],
  [Intercepto], [15,747.72], [$-5,060.34$], [759.95], [$-6.659$], [$< 0.0001$],
  [`Valor Vehículo MXN`], [4,046.56], [0.0547], [0.0017], [32.902], [$< 0.0001$],
  [`Nivel Riesgo (Medio)`], [3,240.35], [6,552.55], [284.23], [23.054], [$< 0.0001$],
  [`Edad Asegurado`], [277.62], [29.53], [13.77], [2.145], [0.0330],
) <tab:ols_sel_coefs>

La lectura sustantiva de estos coeficientes en el contexto actuarial es directa:

- `Valor Vehículo MXN` es el determinante principal de la prima (coeficiente estandarizado de +\$4,046.56 por cada desviación estándar adicional). Manteniendo constantes la edad y el nivel de riesgo, cada \$10,000 MXN adicionales en el valor comercial del vehículo incrementan la prima anual esperada en aproximadamente \$547 MXN (una tasa marginal cercana al 5.47 % del valor asegurado).
- `Nivel Riesgo (Medio)` constituye el segundo factor más influyente (+\$3,240.35 por desviación estándar). Un asegurado clasificado en riesgo Medio paga en promedio \$6,552.55 MXN más al año que un asegurado de riesgo Bajo con la misma edad y el mismo valor vehicular.
- `Edad Asegurado` tiene un efecto positivo moderado (+\$29.53 MXN por año cumplido, equivalente a +\$277.62 por desviación estándar), manteniendo fijos el valor del vehículo y el nivel de riesgo.

#nota[
  Interpretación del signo en `Edad Asegurado`: aunque marginalmente la edad presenta una correlación negativa con la prima anual ($r = -0.377$), su coeficiente parcial en la regresión múltiple es positivo (+\$29.53 MXN/año). Esto ocurre porque los conductores más jóvenes se concentran desproporcionadamente en el segmento de riesgo Medio ($r = -0.527$ con `Nivel Riesgo`); una vez controlado el nivel de riesgo, el efecto neto de la edad dentro de cada segmento resulta ligeramente creciente. Este fenómeno subraya la importancia de interpretar los coeficientes de regresión siempre condicionales al resto de los predictores.
]

La @fig:coeficientes confirma la estabilidad de los parámetros principales entre las cuatro especificaciones: tanto `Valor Vehículo MXN` como `Nivel Riesgo (Medio)` conservan magnitudes prácticamente idénticas en OLS completo, OLS seleccionado, Ridge y Lasso, mientras que `Puntaje Crediticio` y `Kilometraje Anual` muestran pesos marginales muy reducidos en los modelos que no los excluyen.

#imagen(
  image("images/interpretacion/coeficientes.png", width: 84%),
  caption: [Comparación de coeficientes estandarizados entre OLS completo, OLS seleccionado, Ridge y Lasso.],
) <fig:coeficientes>

Finalmente, el diagnóstico de predicciones fuera de muestra del modelo seleccionado (@fig:diagnostico_oof) muestra una alineación muy estrecha con la diagonal ideal $y = hat(y)$ ($R^2_("OOF") = 0.927$, $"RMSE" = \$1,707$ MXN y $"MAE" = \$1,374$ MXN). En el panel de residuos se aprecia que los errores se centran adecuadamente alrededor de cero, pero su dispersión aumenta progresivamente conforme crece la prima predicha (especialmente en pólizas de riesgo Medio por encima de \$20,000 MXN). Esta leve heterocedasticidad sugiere que el porcentaje de prima sobre el valor del vehículo difiere entre grupos de riesgo, por lo que incorporar un término de interacción entre `Valor Vehículo MXN` y `Nivel Riesgo` constituye una línea natural de mejora para iteraciones futuras del modelo.

#imagen(
  image("images/interpretacion/ols_diagnostico_oof.png", width: 94%),
  caption: [Diagnóstico de validación cruzada (10-fold OOF) del modelo final `OLS (Selección)`: valores reales frente a predichos (izquierda) y residuos frente a predicciones (derecha).],
) <fig:diagnostico_oof>

= Conclusiones

El estudio realizado permitió cumplir con el objetivo general de diseñar, evaluar y seleccionar un modelo lineal interpretable para predecir la prima anual de seguros automotrices (`Prima Anual MXN`) a partir del historial de asegurados. Desde la etapa exploratoria se constató que la cartera presenta un balance adecuado entre los segmentos de riesgo Bajo y Medio, con distribuciones diferenciadas y una proporción mínima de valores extremos coherentes con el negocio, lo cual respaldó conservar la totalidad de los registros durante el preprocesamiento. Asimismo, el análisis de agrupamiento jerárquico (@tab:clustering) respondió de forma negativa a la pregunta exploratoria sobre una eventual tercera categoría: los dendrogramas y su elevada concordancia con las etiquetas vigentes confirman que los perfiles naturales de los asegurados se corresponden fielmente con los dos niveles actuales, sin evidencia visual que justifique subdividir la clasificación.

En el plano metodológico y predictivo, la evaluación uniforme mediante validación cruzada de 10 pliegues y criterios de información (@tab:comparacion) demostró que, aunque las cuatro especificaciones lineales alcanzan una capacidad explicativa elevada y estable, el modelo de mínimos cuadrados con selección exhaustiva de variables (`OLS (Selección)`) ofrece la mejor solución integral. Prescindir de `Kilometraje Anual` y `Puntaje Crediticio`, cuya señal informativa quedaba prácticamente absorbida al incorporar `Nivel Riesgo`, evitó redundancia innecesaria y superó simultáneamente al modelo completo, a Ridge y a Lasso tanto en error fuera de muestra como en parsimonia (AIC y BIC). El comportamiento de la regularización $L_1$ confirmó además esta jerarquía estructural al anular progresivamente los mismos predictores redundantes conforme aumentaba la penalización.

Desde la perspectiva actuarial, haber priorizado la familia lineal y evitado transformaciones como PCA garantizó una trazabilidad completa sobre el modelo final (@tab:ols_sel_coefs y @fig:coeficientes). Los resultados evidencian que la tarificación está gobernada fundamentalmente por el valor comercial del vehículo y la categoría de riesgo asignada, complementados por un ajuste moderado asociado a la edad del conductor. Este último hallazgo subraya además la necesidad de interpretar los parámetros de forma condicional dentro de cada perfil de riesgo, evitando lecturas erróneas derivadas de correlaciones marginales con la composición etaria de cada grupo.

Finalmente, la inspección diagnóstica de los residuos fuera de muestra (@fig:diagnostico_oof) delimita con transparencia el alcance actual del modelo lineal aditivo: la dispersión de los errores tiende a ampliarse ligeramente en las pólizas de riesgo Medio con primas elevadas, lo que sugiere que la tasa porcentual aplicada sobre el valor del vehículo difiere entre segmentos. En consecuencia, como líneas naturales de mejora futura se propone evaluar un término de interacción entre `Valor Vehículo MXN` y `Nivel Riesgo` para capturar esa pendiente diferenciada y recalibrar el modelo si en registros posteriores se incorporan pólizas pertenecientes al nivel de riesgo Alto.
