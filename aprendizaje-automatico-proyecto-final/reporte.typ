#import "@local/uady-template:0.2.0": *

#show: reporte.with(
  titulo: "Comparación de modelos de aprendizaje automático para predecir la probabilidad de impago en crédito",
  titulo-corto: "ML aplicado a riesgo de crédito",
  subtitulo: "Proyecto final",
  fecha: "11 de diciembre de 2026",
  autor: "Canudas Zertuche Mario Alexis",
  curso: "Aprendizaje Automático",
  profesor: "Dr. José Luis Batún Cutz",
  universidad: "Universidad Autónoma de Yucatán",
  facultad: "Facultad de Matemáticas",
  logo: logo-uady,
  bibliografia: bibliography("refs.bib"),
)

= Introducción y objetivo

En la gestión actuarial y financiera del riesgo crediticio, distinguir entre clientes cumplidos e incumplidos mediante una regla binaria resulta insuficiente si no se acompaña de una estimación bien calibrada de la probabilidad de impago @yeh2009comparisons. Ante tasas de morosidad minoritarias pero con alto impacto en pérdidas esperadas, la evaluación de modelos debe centrarse en su capacidad discriminante global y en la fidelidad probabilística de sus puntajes @fawcett2006.

El objetivo de este estudio es construir, ajustar y comparar de manera reproducible cuatro clasificadores binarios: Bagging, Bosque aleatorio, Boosting (XGBoost) y Máquina de soporte vectorial con kernel radial (SVM), sobre una misma partición estratificada de la base _Default of Credit Card Clients_ @yeh2009data. Más allá de identificar el modelo con mayor AUC en el conjunto de prueba, el análisis cuantifica la incertidumbre de las diferencias pareadas mediante bootstrap estratificado y evalúa si las probabilidades predichas reproducen la tasa real de incumplimiento observada. Además, ante el desbalance de clases y la prioridad de detectar incumplimientos, se calibra el umbral de decisión probabilístico estrictamente sobre el conjunto de entrenamiento antes de evaluar las matrices de confusión y métricas binarias en prueba.

== Descripción de la base de datos

La base reúne 30,000 clientes de tarjetas de crédito de un banco emisor en Taiwán (octubre de 2005), sin valores faltantes declarados y con 23 variables explicativas originales @yeh2009data @yeh2009comparisons. La variable respuesta binaria registra el incumplimiento de pago al mes siguiente (`1 = incumple`, `0 = cumple`). El perfil demográfico y crediticio comprende el límite de crédito otorgado en dólares taiwaneses (`LIMIT_BAL`, que incluye crédito individual y suplementario), el sexo (`SEX`: 1 hombre, 2 mujer), el nivel educativo (`EDUCATION`: 1 posgrado, 2 universidad, 3 preparatoria, 4 otros), el estado civil (`MARRIAGE`: 1 casado, 2 soltero, 3 otros) y la edad en años (`AGE`). El historial financiero abarca seis meses previos (abril a septiembre de 2005) mediante el estado mensual de pago (`PAY_0`, `PAY_2` a `PAY_6`, donde valores negativos o cero indican pago puntual o sin retraso moroso y valores positivos reflejan meses de atraso), los montos de los estados de cuenta (`BILL_AMT1` a `BILL_AMT6`) y los montos pagados en cada periodo (`PAY_AMT1` a `PAY_AMT6`).

= Datos, análisis exploratorio y preprocesamiento

== Proporción de clases y códigos categóricos

Del total de 30,000 clientes, 6,636 incumplieron su pago (22.12%) y 23,364 cumplieron (77.88%). Dado este desbalance moderado de clases, la tasa de error global resulta poco informativa, un clasificador trivial que prediga siempre cumplimiento alcanza 77.88% de exactitud sin identificar morosos, por lo que se adopta el AUC como métrica principal de discriminación @fawcett2006.

La inspección de frecuencias en las variables categóricas reveló códigos no descritos en la ficha oficial: en `EDUCATION` aparecen los valores `0` (14 registros, 0.00% de incumplimiento), `5` (280 registros, 6.43%) y `6` (51 registros, 15.69%), que en conjunto suman 345 clientes (1.15%); en `MARRIAGE` figura el código `0` con 54 clientes (0.18%, 9.26% de incumplimiento). Para evitar categorías diminutas o referencias espurias al crear variables indicadoras, se consolidaron `{0, 5, 6}` dentro de la categoría `4` (Otros) en educación y `{0}` dentro de `3` (Otros) en estado civil, mientras que `SEX` se recodificó directamente como variable binaria (`1 = hombre`, `0 = mujer`). La @tbl:categoricas resume la composición resultante de los tres factores.

#tabla(
  caption: [Distribución y tasa de incumplimiento de las variables categóricas tras la recodificación.],
  columns: 5,
  [Variable], [Código asignado], [Categoría], [Registros (%)], [Incumplimiento (%)],
  [`SEX`], [`0`], [Mujer (antes 2)], [18,112 (60.37%)], [20.78%],
  [`SEX`], [`1`], [Hombre (antes 1)], [11,888 (39.63%)], [24.17%],
  [`EDUCATION`], [`1`], [Posgrado], [10,585 (35.28%)], [19.23%],
  [`EDUCATION`], [`2`], [Universidad], [14,030 (46.77%)], [23.73%],
  [`EDUCATION`], [`3`], [Preparatoria], [4,917 (16.39%)], [25.16%],
  [`EDUCATION`], [`4`], [Otros (incluye 0, 5, 6)], [468 (1.56%)], [7.05%],
  [`MARRIAGE`], [`1`], [Casado], [13,659 (45.53%)], [23.47%],
  [`MARRIAGE`], [`2`], [Soltero], [15,964 (53.21%)], [20.93%],
  [`MARRIAGE`], [`3`], [Otros (incluye 0)], [377 (1.26%)], [23.61%],
) <tbl:categoricas>

== Distribución por comportamiento de pago

Para explorar la separación marginal entre quienes cumplen y quienes incumplen, se contrastaron las distribuciones numéricas mediante diagramas de caja diferenciados por la respuesta, resaltando los valores fuera de $1.5 times "IQR"$. Como muestra la @fig:boxplots_principales, quienes incumplen tienden a contar con límites de crédito inferiores (mediana de 90,000 NT\$ frente a 150,000 NT\$ en cumplidos), edades prácticamente idénticas (mediana de 34 años en ambos grupos) y, sobre todo, un desplazamiento claro en el estado de pago más reciente (`PAY_0`), cuya mediana sube de `0` (pago al corriente) a `1` (retraso de un mes) entre los morosos.

#imagen(
  image("images/analisis-exploratorio/boxplots_principales.png", width: 84%),
  caption: [Distribución de límite de crédito, edad y estado de pago de septiembre según la respuesta.],
) <fig:boxplots_principales>

En las variables monetarias de estados de cuenta y pagos previos (@fig:boxplots_montos), las escalas presentan una concentración fuerte cerca de cero acompañada de una segunda concentración o cola derecha muy extensa que supera el millón de NT\$. Esta forma bimodal y fuertemente asimétrica, con clientes de consumo nulo o mínimo y un segmento de montos elevados, explica por qué numerosos registros válidos quedan por encima del bigote superior de $1.5 times "IQR"$ sin constituir errores de captura.

#imagen(
  image("images/analisis-exploratorio/boxplots_montos.png", width: 78%),
  caption: [Distribución de saldo y pago previo de septiembre (escala `symlog`) por comportamiento de pago.],
) <fig:boxplots_montos>

== Correlación entre variables

La @fig:corr_ps compara las correlaciones lineales de Pearson ($r$) y monotónicas de Spearman ($rho$) sobre variables representativas del perfil y del último bimestre. Se observa una colinealidad muy alta entre saldos mensuales consecutivos, alcanzando $r = 0.9515$ ($rho = 0.9111$) entre septiembre y agosto (`BILL_AMT1` y `BILL_AMT2`) y $r = 0.9462$ entre mayo y abril, así como correlación moderada-alta entre estados de atraso recientes (`PAY_0` y `PAY_2`: $r = 0.67$, $rho = 0.63$). Por el contrario, entre saldos y pagos de un mismo mes (`BILL_AMT6` con `PAY_AMT6`, por ejemplo), Pearson cae a $r = 0.1155$ mientras Spearman asciende a $rho = 0.5292$, una discrepancia de `0.4137` que evidencia el efecto de las colas pesadas en los montos pagados sobre la covarianza lineal.

#imagen(
  image("images/analisis-exploratorio/correlacion_pearson_spearman.png", width: 86%),
  caption: [Matrices de correlación de Pearson ($r$) y Spearman ($rho$) en variables numéricas representativas.],
) <fig:corr_ps>

Respecto a la variable respuesta (@fig:corr_resp_cat, panel izquierdo), los estados de pago concentran la mayor asociación positiva con el incumplimiento, liderados por `PAY_0` ($r_"pb" = 0.3248$, $rho = 0.2922$) y seguidos en orden decreciente hasta `PAY_6`; el límite de crédito muestra asociación negativa ($r_"pb" = -0.1535$, $rho = -0.1696$) y los pagos previos duplican su asociación bajo Spearman respecto a Pearson por su asimetría extrema. En las categóricas (panel derecho), la correlación punto-biserial captura vínculos demográficos esperados, como soltero frente a edad ($r_"pb" = -0.4666$, $p < 10^(-100)$), casado frente a edad ($r_"pb" = 0.4494$) y posgrado frente a límite de crédito ($r_"pb" = 0.2588$), mientras que sus correlaciones directas con el incumplimiento son débiles ($|r_"pb"| <= 0.05$).

#imagen(
  image("images/analisis-exploratorio/correlacion_respuesta_cat.png", width: 86%),
  caption: [Correlación de las diez principales variables numéricas con el impago (izquierda) y correlaciones punto-biserial de las categóricas consolidadas (derecha).],
) <fig:corr_resp_cat>

== Revisión de valores atípicos

Con el criterio del rango intercuartílico ($1.5 times "IQR"$ y $3.0 times "IQR"$), se cuantificó el peso de los extremos sobre cada bloque numérico (@tbl:iqr y @fig:outliers_iqr). A nivel global, el 56.18% de los clientes presenta al menos una observación fuera de $1.5 times "IQR"$ al considerar las 20 variables numéricas, por lo que recortar o eliminar registros mutilaría más de la mitad de la muestra. Además, en `PAY_0`–`PAY_6` los valores clasificados como atípicos ($>= 2$ meses de retraso) concentran tasas de incumplimiento de 52.29% a 69.55% frente a 16.28%–18.67% dentro del IQR: no son ruido, sino la señal principal de riesgo. De igual modo, los atípicos altos en `PAY_AMT1`–`PAY_AMT6` corresponden a clientes solventes que liquidan montos grandes (10.43%–13.53% de incumplimiento) y los saldos negativos en `BILL_AMT1`–`BILL_AMT6` (entre 590 y 688 registros por mes) reflejan sobrepagos o saldos a favor válidos.

#[
  #show table: set text(size: 8.6pt)
  #tabla(
    caption: [Resumen de valores atípicos por bloque numérico bajo criterio IQR, impacto en escala y tasa de incumplimiento.],
    columns: (1.15fr, 1.0fr, 0.95fr, 0.95fr, 0.65fr, 1.2fr, 1.15fr),
    [Bloque], [Atíp. $1.5 times "IQR"$], [Atíp. $3.0 times "IQR"$], [Razón DE], [Máx. $|z|$], [Incumpl. #box[normal]], [Incumpl. #box[atíp.]],
    [`LIMIT_BAL`], [0.56%], [0.00%], [1.03#sym.times], [6.42], [22.18%], [11.38%],
    [`AGE`], [0.91%], [0.00%], [1.04#sym.times], [4.72], [22.08%], [26.84%],
    [`PAY_0..6`], [9.89–14.70%], [0.43–0.56%], [1.36–1.62#sym.times], [7.29], [16.28–18.67%], [52.29–69.55%],
    [`BILL_AMT1–6`], [7.98–9.08%], [2.62–3.16%], [1.88–2.05#sym.times], [23.32], [22.25–22.32%], [19.88–20.58%],
    [`PAY_AMT1–6`], [8.66–9.98%], [5.15–5.46%], [6.19–8.70#sym.times], [72.84], [23.03–23.28%], [10.43–13.53%],
  ) <tbl:iqr>
]

En consecuencia, se decidió no eliminar ni recortar valores atípicos. Los tres métodos basados en árboles (Bagging, Bosque aleatorio y XGBoost) realizan particiones sobre rangos de orden y son naturalmente robustos frente a colas largas; para la SVM, donde la razón de desviación estándar llega a `8.70x` y $|z|$ alcanza `72.84` en `PAY_AMT2`, se aplicó estandarización estrictamente dentro del flujo de entrenamiento.

#imagen(
  image("images/analisis-exploratorio/outliers_diagnostico_iqr.png", width: 80%),
  caption: [Frecuencia de observaciones atípicas moderadas y extremas (izquierda) y tasa de incumplimiento dentro frente a fuera del rango intercuartílico (derecha).],
) <fig:outliers_iqr>

== Preprocesamiento y partición sin fuga de información

Una vez recodificadas las categorías, `EDUCATION` y `MARRIAGE` se transformaron en variables indicadoras con categoría de referencia omitida (`drop_first = True`), conservando `SEX` como binaria, para conformar una matriz de $p = 26$ predictores (20 numéricos y 6 indicadores categóricos). Antes de cualquier escalamiento, la base se dividió mediante muestreo aleatorio estratificado por la variable respuesta con semilla fija (`SEED = 33`) en 70% entrenamiento (21,000 clientes, 4,645 incumplidos, 22.12%) y 30% prueba (9,000 clientes, 1,991 incumplidos, 22.12%). Para evitar fuga de información, la estandarización de las 20 columnas continuas (`StandardScaler`) se ajustó exclusivamente sobre `X_train` (y dentro de cada pliegue de validación cruzada en el `Pipeline` de la SVM), manteniendo `X_test` intacto hasta la evaluación final.

= Métodos

Se compararon cuatro clasificadores supervisados sobre la misma partición de entrenamiento y prueba:

- *Bagging:* Construye un ensamble de árboles de clasificación profundos sin podar, cada uno entrenado sobre una muestra bootstrap con reemplazo de igual tamaño que el entrenamiento y evaluando todas las $p = 26$ variables en cada división (`max_features = None`). Promedia las probabilidades estimadas en las hojas para reducir la varianza.
- *Bosque aleatorio:* Extiende Bagging restringiendo cada división a una selección aleatoria de `mtry` variables (`max_features`) para descorrelacionar los árboles y disminuir aún más la varianza del ensamble. En ambos ensambles de árboles sin poda, cada árbol deja fuera cerca del 37% de los registros, permitiendo estimar el error y el AUC fuera de bolsa (OOB) sin validación cruzada adicional.
- *Boosting (XGBoost):* Ajusta secuencialmente árboles poco profundos (`max_depth`) donde cada iteración corrige el gradiente de los errores acumulados por la pérdida logística, ponderado por una tasa de aprendizaje baja (`eta`) y submuestreo de filas (`subsample`) junto con detención temprana para controlar el sobreajuste.
- *Máquina de soporte vectorial (SVM) con kernel radial:* Proyecta los predictores estandarizados hacia un espacio implícito mediante el kernel gaussiano $K(x, x') = exp(-gamma ||x - x'||^2)$ buscando el hiperplano de margen máximo regulado por el costo $C$, siguiendo la formulación de Cortes y Vapnik (1995) citada en #cite(<hsu2003>, form: "prose"). Los puntajes continuos requeridos para el AUC provienen de la función de decisión (`decision_function`), mientras que las probabilidades para calibración se obtienen mediante ajuste sigmoidal de Platt dentro del entrenamiento (`probability = True`).

Dado que XGBoost y la SVM no disponen de estimación OOB, ambos comparten la misma partición estratificada de 5 pliegues (`StratifiedKFold`, `SEED = 33`) sobre `X_train`. Dado que el corte estándar de `0.5` penaliza la detección de la clase minoritaria (`22.12%` de incumplimientos), se calibró un umbral específico $t^*$ sin fuga de información sobre predicciones fuera de muestra del entrenamiento (probabilidades OOB en Bagging y Bosque aleatorio; validación cruzada de 5 pliegues en Boosting y la submuestra de la SVM) maximizando el índice de Youden $J = "Sensibilidad" + "Especificidad" - 1$, equivalente al punto de iso-desempeño de pendiente $m = 1$ en @fawcett2006 cuando el costo de omitir un impago compensa el desbalance de clases. En la evaluación final sobre `X_test`, además de las curvas ROC y matrices de confusión bajo $t^*$, la incertidumbre del AUC se cuantificó generando $B = "1,000"$ remuestras bootstrap estratificadas pareadas sobre los 9,000 registros de prueba (idénticas para los cuatro modelos) para construir intervalos de percentiles del 95% individuales y para todas las diferencias entre pares.

Finalmente, siguiendo a #cite(<yeh2009comparisons>, form: "prose"), se evaluó si las probabilidades predichas representan la probabilidad real de impago mediante el Sorting Smoothing Method (SSM). Tras ordenar el conjunto de prueba de menor a mayor probabilidad predicha, la probabilidad real observada en el orden $i$ se estima como el promedio móvil centrado con parámetro $n = 50$ (ventana de $2n + 1 = 101$ clientes):

#formula[
  $ P_i = frac(Y_(i-n) + Y_(i-n+1) + dots.c + Y_i + dots.c + Y_(i+n-1) + Y_(i+n), 2n + 1) $
]

Sobre los pares $(hat(p)_i, P_i)$ se ajusta la regresión lineal simple $Y = A + B X$; un estimador probabilístico fiel exhibe un coeficiente de determinación $R^2$ cercano a `1`, pendiente $B approx 1$ e intercepto $A approx 0$.

= Elección de hiperparámetros

== Bagging

Para Bagging (`max_features = None`, sin poda) se evaluó primero el error OOB entre 50 y 500 árboles en incrementos de 50 (@fig:bag_ntree). La curva desciende con rapidez hasta 250 árboles y se estabiliza en torno a `0.187` a partir de `ntree = 300` (Error OOB `0.1870`), dentro de `0.0005` del mínimo explorado y sin mejora sustancial hasta 500 árboles, por lo que se fijó `ntree = 300`. Manteniendo fijo ese tamaño de ensamble, se exploró `nodesize` (`min_samples_leaf`) en `[1, 5, 10, 20, 40, 80, 120]` (@fig:bag_nodesize): al impedir hojas de tamaño mínimo unitario (que sobreajustan en presencia de ruido), el AUC OOB crece de `0.7608` (`nodesize = 1`) hasta alcanzar su máximo interior en `nodesize = 80` (`AUC OOB = 0.7827`, `Error OOB = 0.1807`), descendiendo luego a `0.7821` en `120`.

#imagen(
  image("images/modelos/bagging_oob_ntree.png", width: 74%),
  caption: [Error OOB frente al número de árboles en Bagging (`ntree = 300` elegido).],
) <fig:bag_ntree>

#imagen(
  image("images/modelos/bagging_auc_nodesize.png", width: 74%),
  caption: [AUC OOB frente al tamaño mínimo de hoja en Bagging (`nodesize = 80` elegido).],
) <fig:bag_nodesize>

== Bosque aleatorio

En Bosque aleatorio (`max_depth = None`) el error OOB se estabiliza antes que en Bagging gracias a la menor correlación entre árboles (@fig:rf_ntree): en `ntree = 200` alcanza un mínimo interior con `Error OOB = 0.1868` y oscila alrededor de ese nivel hasta 500 árboles. Al barrer `mtry` entre `1` y `p = 26` con `nodesize = 1` (@fig:rf_mtry), el óptimo interior se ubica en `mtry = 6` (`AUC OOB = 0.7611`), ligeramente superior a $floor(sqrt(26)) = 5$ y por encima del caso equivalente a Bagging (`mtry = p = 26`, `AUC OOB = 0.7590`), lo que confirma la ganancia de la selección aleatoria de variables. Con `ntree = 200` y `mtry = 6`, el ajuste de `nodesize` (@fig:rf_nodesize) alcanza su máximo interior en `nodesize = 40` (`AUC OOB = 0.7831`), superando a `nodesize = 1` en más de dos centésimas de AUC.

#imagen(
  image("images/modelos/rf_oob_ntree.png", width: 74%),
  caption: [Error OOB frente al número de árboles en Bosque aleatorio (`ntree = 200` elegido).],
) <fig:rf_ntree>

#imagen(
  image("images/modelos/rf_auc_mtry.png", width: 74%),
  caption: [AUC OOB frente a `mtry` en Bosque aleatorio, marcando `mtry = 6` y el caso Bagging (`p = 26`).],
) <fig:rf_mtry>

#imagen(
  image("images/modelos/rf_auc_nodesize.png", width: 74%),
  caption: [AUC OOB frente a `nodesize` en Bosque aleatorio (`nodesize = 40` elegido).],
) <fig:rf_nodesize>

== Boosting (XGBoost)

Se exploró la malla conjunta de `eta` en `[0.005, 0.01, 0.03, 0.05, 0.10]` y `max_depth` en `[2, 3, 4, 5, 6, 8]` con validación cruzada estratificada de 5 pliegues y detención temprana (`early_stopping_rounds = 30`, `colsample_bytree = 0.8`). Como muestra la @fig:xgb_depth_eta, al extender la búsqueda por debajo de `0.01` hasta `0.005` se confirma que `eta = 0.01` y `max_depth = 5` conforman un máximo estrictamente interior (`AUC CV = 0.7844`, superando tanto a `eta = 0.005` con `0.7841` como a `eta = 0.03` con `0.7837`), mientras que profundidades mayores a 5 degradan la generalización (sobre todo con `eta = 0.10`). Al ajustar posteriormente `subsample` en `[0.5, 0.6, 0.7, 0.8, 0.9, 1.0]`, el valor interior `subsample = 0.6` elevó el AUC CV a `0.7847 ± 0.0086` en `nrounds = 487`. La @fig:xgb_nrounds confirma que tras la iteración 487 el AUC de entrenamiento continúa subiendo hacia `0.84` mientras el de validación alcanza una meseta plana.

#imagen(
  image("images/modelos/xgb_auc_maxdepth_eta.png", width: 76%),
  caption: [AUC de validación cruzada (5 pliegues, barras de $plus.minus 1$ DE) frente a `max_depth` por tasa de aprendizaje `eta`.],
) <fig:xgb_depth_eta>

#imagen(
  image("images/modelos/xgb_auc_nrounds.png", width: 76%),
  caption: [AUC de entrenamiento y validación cruzada ($plus.minus 1$ DE) frente a `nrounds`, con la iteración `487` marcada.],
) <fig:xgb_nrounds>

== Máquina de soporte vectorial con kernel radial

Debido al costo cuadrático-cúbico de ajustar SVM no lineales sobre 21,000 registros en validación cruzada, se siguió la estrategia de dos etapas de #cite(<hsu2003>, form: "prose") utilizando una submuestra estratificada de 5,000 registros del conjunto de entrenamiento (como permite la especificación del proyecto): primero una malla gruesa en potencias de dos ($log_2 C in [-5, 15]$ y $log_2 gamma in [-15, 3]$ con paso 2) y luego una malla refinada $5 times 5$ alrededor del óptimo grueso ($log_2 C in [5, 9]$ y $log_2 gamma in [-9, -5]$ con paso 1) usando `StratifiedKFold` de 5 pliegues y `Pipeline` con `StandardScaler` sin fuga. La @fig:svm_heatmap muestra que el máximo interior en la malla refinada se obtiene exactamente en el centro ($log_2 C = 7$, $C = 128$; $log_2 gamma = -7$, $gamma = 2^(-7) approx 0.0078$), con un AUC CV de `0.7140 ± 0.0221`. Finalmente, el `Pipeline` completo se reajustó con estos hiperparámetros sobre los 21,000 registros de `X_train`.

#imagen(
  image("images/modelos/svm_mapa_calor_auc.png", width: 84%),
  caption: [Mapas de calor del AUC de validación cruzada (5 pliegues) en la malla gruesa y refinada sobre submuestra estratificada ($n = "5,000"$), con el óptimo interior marcado.],
) <fig:svm_heatmap>

= Evaluación final y comparación de modelos

== Desempeño en prueba y matrices de confusión

Al evaluar los cuatro modelos finales una sola vez sobre los 9,000 clientes de prueba (`X_test`), los tres métodos basados en árboles superaron de forma consistente a la SVM radial en AUC (@tbl:resultados). Boosting (XGBoost) alcanzó el AUC más alto (`0.7840`), seguido de cerca por Bosque aleatorio (`0.7824`) y Bagging (`0.7803`), mientras que SVM radial obtuvo `0.7243`.

#[
  #show table: set text(size: 7.4pt, hyphenate: false)
  #tabla(
    caption: [Desempeño integral de los cuatro clasificadores en entrenamiento, prueba ($n = "9,000"$), bootstrap ($B = "1,000"$), umbral calibrado y matriz de confusión.],
    columns: (1.36fr, 1.62fr, 0.64fr, 0.66fr, 1.32fr, 0.78fr, 0.60fr, 0.58fr, 0.76fr, 0.58fr, 0.48fr),
    [Modelo], [Hiperparámetros], [AUC entr.], [AUC prueb.], [IC 95%], [Umbral], [Exact.], [Sens.], [Espec.], [Prec.], [F1],
    [#box[Boosting (XGB)]], [`nrounds=487`, `eta=0.01`, `depth=5`, `sub=0.6`], [0.7847], [0.7840], [#box[[0.7726, 0.7953]]], [0.2511], [0.7790], [0.5932], [0.8318], [0.5004], [0.5429],
    [#box[Bosque aleat.]], [`ntree=200`, `mtry=6`, `nodesize=40`], [0.7831], [0.7824], [#box[[0.7709, 0.7938]]], [0.2189], [0.7470], [0.6359], [0.7786], [0.4493], [0.5265],
    [#box[Bagging]], [`ntree=300`, `nodesize=80`], [0.7827], [0.7803], [#box[[0.7688, 0.7917]]], [0.2206], [0.7486], [0.6349], [0.7809], [0.4514], [0.5277],
    [#box[SVM radial]], [$C = 2^7$, $gamma = 2^(-7)$], [0.7140], [0.7243], [#box[[0.7107, 0.7389]]], [0.1941], [0.7990], [0.4505], [0.8980], [0.5565], [0.4979],
  ) <tbl:resultados>
]

Al sustituir el corte estándar por los umbrales calibrados fuera de muestra ($t^* = 0.2511$ en Boosting, $0.2189$ en Bosque aleatorio, $0.2206$ en Bagging y $0.1941$ en SVM radial), las matrices de confusión (@fig:cm) muestran un salto sustancial en la detección de incumplimientos respecto a `0.5`: Bosque aleatorio capta 1,266 de 1,991 morosos (`63.59%`, especificidad `77.86%`, exactitud `74.70%`, F1 `0.5265`) y Bagging identifica 1,264 (`63.49%`, F1 `0.5277`), mientras que Boosting logra el mejor equilibrio operativo con 1,181 casos detectados (`59.32%`), especificidad de `83.18%`, exactitud de `77.90%`, precisión de `50.04%` y el mayor F1 (`0.5429`); la SVM radial alcanza `45.05%` de sensibilidad (897 de 1,991) con especificidad de `89.80%` y F1 de `0.4979`. Este contraste confirma que los umbrales cercanos a la prevalencia priorizan la captura de riesgo a costa de una fracción controlada de falsas alarmas.

#imagen(
  image("images/evaluacion/matrices_confusion.png", width: 82%),
  caption: [Matrices de confusión de los cuatro clasificadores sobre el conjunto de prueba ($n = "9,000"$) usando el umbral calibrado $t^*$ de cada modelo.],
) <fig:cm>

== Curvas ROC y análisis bootstrap

La @fig:roc superpone las curvas ROC de prueba: Boosting, Bosque aleatorio y Bagging discurren prácticamente acoplados a lo largo de todo el rango de tasas de falsos positivos, separándose claramente de la SVM radial a partir de $"FPR" approx 0.06$. La distribución bootstrap del AUC con $B = "1,000"$ remuestras estratificadas pareadas (@fig:boot) ilustra tanto el traslape estrecho entre los tres ensambles de árboles como la brecha superior a cinco puntos porcentuales respecto a la SVM.

#imagen(
  image("images/evaluacion/roc_comparacion.png", width: 66%),
  caption: [Curvas ROC de los cuatro modelos sobre el conjunto de prueba, con el AUC correspondiente en la leyenda.],
) <fig:roc>

#imagen(
  image("images/evaluacion/bootstrap_auc.png", width: 70%),
  caption: [Distribución bootstrap del AUC en prueba ($B = "1,000"$ remuestras estratificadas; bigotes al intervalo de percentiles del 95% y rombo en el AUC puntual).],
) <fig:boot>

Las diferencias pareadas (@tbl:diffs) precisan la comparación estadística: Boosting (XGBoost) supera de manera estadísticamente significativa a Bagging (`+0.0036`, IC 95% `[0.0005, 0.0065]`, no contiene al `0`) y a la SVM radial (`+0.0597`, IC `[0.0488, 0.0699]`), pero el intervalo de su diferencia frente a Bosque aleatorio (`+0.0015`, IC `[-0.0012, 0.0042]`) sí contiene al `0`, al igual que el de Bosque aleatorio frente a Bagging (`[-0.0001, 0.0041]`). En consecuencia, existe un empate estadístico en poder discriminante entre Boosting y Bosque aleatorio, por lo que la decisión final debe apoyarse en criterios adicionales como la calibración probabilística.

#[
  #show table: set text(size: 8.8pt)
  #tabla(
    caption: [Diferencias pareadas de AUC en prueba entre pares de modelos e intervalos de percentiles bootstrap del 95% ($B = "1,000"$).],
    columns: (2.6fr, 0.95fr, 0.95fr, 0.95fr, 0.95fr),
    [Comparación], [Dif. AUC prueba], [IC 95% inf.], [IC 95% sup.], [¿Contiene al 0?],
    [Boosting (XGBoost) #sym.minus Bosque aleatorio], [0.0015], [-0.0012], [0.0042], [Sí],
    [Boosting (XGBoost) #sym.minus Bagging], [0.0036], [0.0005], [0.0065], [No],
    [Boosting (XGBoost) #sym.minus SVM radial], [0.0597], [0.0488], [0.0699], [No],
    [Bosque aleatorio #sym.minus Bagging], [0.0021], [-0.0001], [0.0041], [Sí],
    [Bosque aleatorio #sym.minus SVM radial], [0.0581], [0.0470], [0.0685], [No],
    [Bagging #sym.minus SVM radial], [0.0560], [0.0446], [0.0669], [No],
  ) <tbl:diffs>
]

== Calibración de probabilidad de impago (SSM)

Para romper el empate estadístico en AUC desde la perspectiva actuarial de estimación del riesgo, se aplicó el método SSM ($n = 50$, ventana de 101 observaciones) a las probabilidades predichas sobre prueba (@tbl:ssm). Boosting (XGBoost) logra el mayor coeficiente de determinación ($R^2 = 0.9709$), con pendiente $B = 1.0311$ muy próxima a la unidad e intercepto prácticamente nulo ($A = -0.0061$), superando incluso la referencia reportada originalmente para redes neuronales en #cite(<yeh2009comparisons>, form: "prose") ($R^2 = 0.9647$). Bosque aleatorio ($R^2 = 0.9554$, $B = 1.0682$) y Bagging ($R^2 = 0.9531$, $B = 1.0159$) mantienen una calibración sólida aunque con mayor dispersión en probabilidades medias (@fig:ssm_arboles y @fig:ssm_otros), mientras que la SVM radial ($R^2 = 0.8877$) exhibe oscilaciones pronunciadas por encima de `0.40` derivadas de ajustar un escalador sigmoidal posterior sobre un margen no probabilístico.

#tabla(
  caption: [Regresión lineal entre probabilidad real estimada (SSM, $n = 50$) y probabilidad predicha en prueba.],
  columns: 6,
  [Modelo], [Pendiente ($B$)], [Intercepto ($A$)], [$R^2$], [$|B - 1|$], [$|A|$],
  [Boosting (XGBoost)], [1.0311], [-0.0061], [0.9709], [0.0311], [0.0061],
  [Bosque aleatorio], [1.0682], [-0.0145], [0.9554], [0.0682], [0.0145],
  [Bagging], [1.0159], [-0.0025], [0.9531], [0.0159], [0.0025],
  [SVM radial], [1.0385], [-0.0090], [0.8877], [0.0385], [0.0090],
) <tbl:ssm>

#imagen(
  image("images/evaluacion/ssm_calibracion_arboles.png", width: 72%),
  caption: [Probabilidad real estimada (SSM) frente a probabilidad predicha en Boosting (XGBoost) y Bosque aleatorio.],
) <fig:ssm_arboles>

#imagen(
  image("images/evaluacion/ssm_calibracion_otros.png", width: 72%),
  caption: [Probabilidad real estimada (SSM) frente a probabilidad predicha en Bagging y SVM radial.],
) <fig:ssm_otros>

= Conclusiones

El mejor clasificador del estudio es Boosting (XGBoost) (`nrounds = 487`, `eta = 0.01`, `max_depth = 5`, `subsample = 0.6`), pues alcanza el mayor AUC en prueba (`0.7840`, IC 95% `[0.7726, 0.7953]`), el mayor puntaje F1 (`0.5429`) y el mejor compromiso operativo tras calibrar el umbral fuera de muestra ($t^* = 0.2511$, sensibilidad de `59.32%` y especificidad de `83.18%`), superando significativamente tanto a Bagging como a la SVM radial en el bootstrap pareado. Aunque su diferencia en AUC frente a Bosque aleatorio (`0.7824`, diferencia de `+0.0015`, IC `[-0.0012, 0.0042]`) no es estadísticamente distinta de cero, XGBoost destaca claramente en el criterio adicional de calibración probabilística mediante SSM ($R^2 = 0.9709$, pendiente $B = 1.0311$ e intercepto $A = -0.0061$ frente a $R^2 = 0.9554$ y $B = 1.0682$ de Bosque aleatorio), propiedad crítica para estimar pérdidas esperadas o fijar primas de riesgo crediticio.

Al comparar el desempeño entre entrenamiento y prueba no se observa sobreajuste en ningún modelo: en Boosting (`0.7847` CV frente a `0.7840` prueba), Bosque aleatorio (`0.7831` OOB frente a `0.7824` prueba) y Bagging (`0.7827` OOB frente a `0.7803` prueba) la caída es inferior a `0.0025`; en SVM radial (`0.7140` CV en submuestra frente a `0.7243` prueba) el ajuste sobre los 21,000 registros completos incluso mejora el AUC respecto a la submuestra de búsqueda. No obstante, su desempeño queda casi seis puntos por debajo de los ensambles de árboles debido a la presencia de interacciones discretas (`PAY_0`–`PAY_6`) y colas monetarias muy asimétricas (`|z|` hasta `72.84`) que distorsionan las distancias euclidianas del kernel radial.

Entre las limitaciones principales del estudio destacan que el ajuste de la SVM y la calibración de su umbral se realizaron sobre una submuestra de 5,000 registros por costo computacional, y que aunque los umbrales se calibraron con el índice de Youden para priorizar la detección de impagos sin fuga de información, en una operación crediticia real el punto de corte debe derivarse de una matriz explícita de costos actuariales (`LGD`, `EAD` y margen financiero). Con mayor tiempo convendría ajustar parámetros de regularización (`reg_alpha`, `reg_lambda` y `colsample_bytree`) en XGBoost, evaluar transformaciones de cola como `log1p` o escalamiento robusto antes de la SVM para mitigar el peso de `PAY_AMT`, e incorporar razones de utilización de crédito (`BILL_AMT / LIMIT_BAL`). Todo el análisis es íntegramente reproducible en `codigo.qmd` (y `notebook.ipynb`), descargando la base directamente desde el repositorio UCI con semilla fija `SEED = 33` y sin rutas absolutas.

#nota(titulo:"Declaración de uso de inteligencia artificial")[Para el diseño y la redacción de este reporte se partió de la estructura, el enfoque metodológico y los contenidos base definidos por el autor, junto con la plantilla y los lineamientos gráficos proporcionados. A partir de esta base, se empleó un agente de inteligencia artificial como apoyo para redactar y articular las secciones con los resultados del análisis, estilizar tablas y figuras conforme al diseño propuesto, y auditar y refinar el código en Python y Typst. Todas las decisiones analíticas, la selección de fuentes y el contenido final fueron revisados y validados directamente por el autor.]
