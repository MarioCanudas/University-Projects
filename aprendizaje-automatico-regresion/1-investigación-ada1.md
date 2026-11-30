# 1. Medidas de asociación: eta cuadrada, correlación punto-biserial y correlación de Spearman

## 1.1. Introducción

Las medidas de asociación permiten describir en qué grado dos variables se relacionan. La medida adecuada depende, sobre todo, del tipo de variables y de la pregunta de interés. No es equivalente comparar promedios entre grupos, evaluar si dos variables conservan un orden semejante o estudiar una relación lineal entre cantidades.

Este documento se concentra en tres medidas que cubren combinaciones frecuentes de variables:

- **Eta cuadrada ($\eta^2$):** para una variable categórica y una variable numérica, especialmente cuando la variable categórica tiene más de dos grupos.
- **Correlación punto-biserial ($r_{pb}$):** para una variable categórica binaria y una variable numérica.
- **Correlación de Spearman ($\rho_s$):** para variables ordinales, o para variables numéricas cuya relación es monótona.

Ninguna de estas medidas demuestra causalidad. Una asociación puede deberse a una relación causal, a variables no consideradas o a características del diseño. Asimismo, el tamaño de la asociación y su significancia estadística responden a preguntas distintas: el coeficiente describe la magnitud observada, mientras que el valor p evalúa la evidencia contra una hipótesis de ausencia de asociación bajo ciertos supuestos.

## 1.2. Criterio inicial de elección

| Tipo de variable 1 | Tipo de variable 2 | Medida recomendada | Pregunta que responde |
|---|---|---|---|
| Categórica nominal con dos o más grupos | Numérica | Eta cuadrada | ¿Qué proporción de la variabilidad de la respuesta se asocia con las diferencias entre grupos? |
| Categórica binaria | Numérica | Punto-biserial | ¿Qué tan asociada está la pertenencia a uno de dos grupos con una variable numérica? |
| Ordinal y ordinal; ordinal y numérica; numérica y numérica | Numérica u ordinal | Spearman | ¿Existe una relación monótona entre los órdenes de las variables? |

La elección debe acompañarse de una revisión gráfica. Para eta cuadrada y punto-biserial, los diagramas de caja o de violín permiten observar las diferencias entre grupos. Para Spearman, un diagrama de dispersión, incluso si una variable es ordinal, ayuda a comprobar si la tendencia es aproximadamente monótona. Un coeficiente aislado no muestra valores atípicos, asimetrías ni patrones curvos.

## 1.3. Variables del conjunto de datos Boston

El archivo `data.csv` contiene 506 observaciones de zonas residenciales de Boston y 13 variables. Aunque todas las columnas están almacenadas mediante números, esto no significa que todas sean cuantitativas: `chas` representa dos categorías y `rad` es un índice con nueve niveles. `medv` es la variable de respuesta habitual y las demás columnas describen características de cada zona.

| Variable | Descripción breve | Tipo estadístico |
|---|---|---|
| `crim` | Tasa de criminalidad per cápita por localidad | Cuantitativa continua |
| `zn` | Porcentaje de suelo residencial destinado a lotes de más de 25 000 pies cuadrados | Cuantitativa continua (porcentaje) |
| `indus` | Porcentaje de acres dedicados a negocios no minoristas | Cuantitativa continua (porcentaje) |
| `chas` | Indica si la zona colinda con el río Charles: 1 = sí y 0 = no | Categórica nominal binaria |
| `nox` | Concentración de óxidos de nitrógeno, en partes por diez millones | Cuantitativa continua |
| `rm` | Número promedio de habitaciones por vivienda | Cuantitativa continua |
| `age` | Porcentaje de viviendas ocupadas construidas antes de 1940 | Cuantitativa continua (porcentaje) |
| `dis` | Distancia ponderada a cinco centros de empleo de Boston | Cuantitativa continua |
| `rad` | Índice de accesibilidad a autopistas radiales; en el archivo toma nueve niveles | Categórica ordinal, codificada con enteros |
| `tax` | Tasa de impuesto a la propiedad por cada 10 000 dólares | Cuantitativa discreta |
| `ptratio` | Razón de estudiantes por docente en la localidad | Cuantitativa continua |
| `lstat` | Porcentaje de población clasificada como de estatus socioeconómico bajo en la fuente original | Cuantitativa continua (porcentaje) |
| `medv` | Valor mediano de las viviendas ocupadas, expresado en miles de dólares | Cuantitativa continua; variable de respuesta |

### 1.3.1. Relación entre las variables y las medidas de asociación

La naturaleza de cada variable orienta la elección de la medida. Para estudiar la relación de `medv` con `chas` corresponde la **correlación punto-biserial**, porque se comparan una variable binaria y una cuantitativa. El signo indicará qué categoría de `chas` presenta valores de vivienda mayores según la codificación 0/1, y la magnitud resumirá la intensidad de la diferencia entre ambos grupos.

Para analizar `medv` según los niveles de `rad` resulta adecuada **eta cuadrada**. Esta medida permite tratar cada nivel del índice como un grupo y expresa qué proporción de la variabilidad de `medv` está asociada con las diferencias entre esos grupos, sin suponer que la distancia entre los códigos de `rad` sea uniforme. Si el objetivo fuera estudiar específicamente una tendencia creciente o decreciente a través del orden de `rad`, también podría calcularse Spearman, pero respondería una pregunta distinta.

La **correlación de Spearman** puede utilizarse entre `medv` y las variables cuantitativas `crim`, `zn`, `indus`, `nox`, `rm`, `age`, `dis`, `tax`, `ptratio` y `lstat`, así como entre pares de estas variables. Es especialmente útil en este conjunto porque varias distribuciones son asimétricas, contienen valores extremos o pueden relacionarse de forma monótona sin hacerlo linealmente. Spearman permite conocer la dirección y la intensidad de esas tendencias a partir de los rangos.

Estas medidas se usan en el **análisis exploratorio de datos** porque condensan patrones que después deben verificarse con gráficos. Ayudan a identificar variables potencialmente relacionadas con `medv`, detectar predictores redundantes, orientar hipótesis y decidir si conviene explorar transformaciones o relaciones no lineales antes de construir un modelo. No obstante, no demuestran causalidad ni sustituyen la revisión de diagramas de dispersión, cajas o violines, ya que un mismo coeficiente puede ocultar valores atípicos, grupos desbalanceados o patrones no monótonos.

## 1.4. Eta cuadrada

### 1.4.1. Propósito y tipo de variables

La eta cuadrada se utiliza cuando se compara una respuesta numérica entre grupos definidos por una variable categórica. Es un tamaño de efecto habitual en el análisis de varianza (ANOVA). Por ejemplo, puede cuantificar la asociación entre el método de enseñanza —presencial, híbrido o en línea— y la calificación final de un curso.

En un diseño de un factor, la eta cuadrada se define como:

$$
\eta^2 = \frac{SS_{\text{entre grupos}}}{SS_{\text{total}}},
$$

donde $SS_{\text{entre grupos}}$ representa la variabilidad explicada por las diferencias entre las medias de los grupos y $SS_{\text{total}}$ representa la variabilidad total de la respuesta. Por ello, $\eta^2$ toma valores entre 0 y 1.

### 1.4.2. Interpretación

Un valor de $\eta^2 = 0.18$ indica que, en la muestra analizada, el 18 % de la variabilidad de la respuesta está asociada con las diferencias entre los grupos. No significa que el factor sea la causa del 18 % de los resultados ni que el 82 % restante sea error; esa parte puede estar vinculada con otras variables no incluidas y con la variabilidad individual.

Eta cuadrada no tiene signo. A diferencia de una correlación positiva o negativa, no indica qué grupo presenta valores más altos ni establece un orden entre categorías. Esta información debe complementarse con las medias, las desviaciones estándar y una visualización de cada grupo.

No conviene aplicar de manera rígida etiquetas como efecto pequeño, mediano o grande. La importancia de una proporción de varianza depende del área de estudio, de la precisión de la medición y de las consecuencias prácticas de las diferencias observadas.

### 1.4.3. Supuestos y precauciones

El cálculo descriptivo de $\eta^2$ puede obtenerse siempre que se disponga de una respuesta numérica y grupos bien definidos. Sin embargo, si se acompaña de una prueba ANOVA y de un valor p, se deben considerar sus condiciones de inferencia: observaciones independientes, varianzas razonablemente homogéneas y residuos aproximadamente normales, en especial con muestras pequeñas.

También debe verificarse que cada categoría tenga suficiente información. Un grupo muy reducido puede producir una media poco estable y dar una impresión engañosa de la separación entre grupos. Los valores atípicos pueden afectar las medias y, por tanto, la partición de la variabilidad en sumas de cuadrados.

En diseños con varios factores es importante distinguir entre eta cuadrada y eta cuadrada parcial. La segunda se expresa como:

$$
\eta_p^2 = \frac{SS_{\text{efecto}}}{SS_{\text{efecto}} + SS_{\text{error}}}.
$$

La eta cuadrada parcial excluye de su denominador la variabilidad atribuida a otros efectos del modelo. Por esta razón, los valores de $\eta^2$ y $\eta_p^2$ no son intercambiables y debe indicarse con claridad cuál se está reportando. Además, en muestras pequeñas, $\eta^2$ tiende a sobreestimar el efecto poblacional; $\omega^2$ es una alternativa menos sesgada cuando se requiere una estimación más conservadora.

## 1.5. Correlación punto-biserial

### 1.5.1. Propósito y tipo de variables

La correlación punto-biserial se emplea cuando una variable es categórica con exactamente dos categorías y la otra es numérica. Algunos ejemplos son la relación entre aprobar o no aprobar una asignatura y la puntuación obtenida en un examen diagnóstico; o entre recibir una beca y el promedio académico.

La variable binaria suele codificarse como 0 y 1. La correlación punto-biserial es matemáticamente equivalente a calcular la correlación de Pearson con esa codificación. Su expresión es:

$$
r_{pb} = \frac{M_1-M_0}{s_y}
\sqrt{\frac{n_1n_0}{n(n-1)}},
$$

donde $M_1$ y $M_0$ son las medias de la variable numérica en los grupos codificados como 1 y 0, $s_y$ es la desviación estándar muestral de la respuesta, $n_1$ y $n_0$ son los tamaños de los grupos y $n$ es el tamaño de muestra total.

### 1.5.2. Interpretación

El coeficiente $r_{pb}$ se encuentra entre -1 y 1. Su magnitud describe la intensidad de la asociación y su signo depende de la codificación de la variable binaria. Si el grupo con código 1 tiene una media mayor que el grupo con código 0, el coeficiente será positivo; al invertir los códigos, cambiará el signo, aunque la intensidad no se modifica.

Por ejemplo, si se codifica `beca = 1` y `sin beca = 0`, un valor de $r_{pb}=0.35$ indica que, en la muestra, recibir una beca se asocia con promedios más altos. No debe interpretarse como una mejora causada necesariamente por la beca, pues puede haber criterios de asignación u otras variables asociadas con el desempeño académico.

En un análisis con exactamente dos grupos, la prueba de significancia de $r_{pb}$ es equivalente a la prueba t de Student para comparar medias bajo el supuesto de varianzas iguales. Además, en un ANOVA de un factor con los mismos dos grupos, $r_{pb}^2$ coincide con $\eta^2$. Esta equivalencia no significa que ambas medidas respondan exactamente con la misma redacción: el punto-biserial conserva una dirección condicionada por la codificación, mientras que eta cuadrada resume proporción de varianza y no tiene signo.

### 1.5.3. Supuestos y precauciones

Para describir los datos, es fundamental que la variable dicotómica represente grupos reales o una clasificación con significado. Convertir una variable numérica en dos categorías de forma artificial —por ejemplo, edad alta y baja a partir de la mediana— elimina información y puede distorsionar la asociación.

Cuando se usa la prueba asociada al coeficiente, deben examinarse la independencia de las observaciones, la distribución de la variable numérica dentro de cada grupo y la homogeneidad de las varianzas. Una gran diferencia de varianzas, grupos muy desbalanceados o valores extremos pueden hacer que la interpretación basada en medias sea menos estable. En tales casos, resulta útil complementar el análisis con gráficos y, si corresponde, con métodos robustos o basados en rangos.

## 1.6. Correlación de Spearman

### 1.6.1. Propósito y tipo de variables

La correlación de Spearman mide la asociación monótona entre dos variables. Es adecuada cuando las variables son ordinales, cuando una es ordinal y la otra numérica, o cuando ambas son numéricas pero no se desea suponer una relación lineal ni normalidad conjunta.

En lugar de trabajar directamente con los valores originales, Spearman transforma cada variable en rangos y calcula la correlación entre esos rangos. Cuando no hay empates, puede expresarse como:

$$
\rho_s = 1 - \frac{6\sum_{i=1}^{n}d_i^2}{n(n^2-1)},
$$

donde $d_i$ es la diferencia entre los rangos de las dos variables para la observación $i$. Cuando hay empates, se asignan rangos promedio y se calcula la correlación de Pearson entre los rangos; en ese caso, no debe emplearse la fórmula simplificada de manera directa.

### 1.6.2. Interpretación

El coeficiente $\rho_s$ toma valores entre -1 y 1. Un valor positivo indica que, en términos generales, al aumentar una variable también aumentan los rangos de la otra. Un valor negativo indica que los rangos de una tienden a disminuir cuando los de la otra aumentan. Un valor cercano a cero indica poca o nula asociación monótona.

La palabra *monótona* es central. La relación no necesita formar una línea recta: puede aumentar rápidamente al inicio y después estabilizarse, y Spearman todavía puede reflejar una asociación alta. En cambio, una relación en forma de U puede tener una asociación fuerte pero un coeficiente de Spearman cercano a cero, porque no mantiene una sola dirección a lo largo de todos los valores.

Un ejemplo frecuente es la relación entre el nivel de satisfacción, medido en una escala ordinal de 1 a 5, y el tiempo de espera. Un valor de $\rho_s=-0.52$ indicaría que los mayores tiempos de espera se asocian con niveles de satisfacción más bajos, sin asumir que la distancia entre “satisfecho” y “muy satisfecho” sea igual a la distancia entre otras categorías.

### 1.6.3. Supuestos y precauciones

Spearman requiere pares de observaciones independientes y variables que puedan ordenarse. No exige normalidad de las variables ni una relación lineal. Sin embargo, sí requiere que una tendencia monótona sea una representación razonable del patrón que se desea resumir.

Los valores atípicos afectan menos a Spearman que a Pearson porque se utilizan rangos, pero no dejan de ser relevantes: un valor extremo puede alterar el orden relativo, sobre todo en muestras pequeñas. Los empates son habituales en escalas ordinales y se manejan asignando rangos promedio; aun así, una gran cantidad de empates limita la cantidad de información disponible sobre el orden y debe mencionarse al interpretar los resultados.

La prueba de significancia asociada a Spearman evalúa, en términos generales, la hipótesis de ausencia de asociación monótona. Con muestras pequeñas o distribuciones particulares, un procedimiento de permutación puede proporcionar una evaluación más adecuada que una aproximación asintótica.

## 1.7. Comparación entre las tres medidas

| Medida | Variables adecuadas | Rango | Dirección | Interpretación principal |
|---|---|---:|---|---|
| Eta cuadrada ($\eta^2$) | Categórica con dos o más grupos y numérica | 0 a 1 | No | Proporción de variabilidad de la respuesta asociada con las diferencias entre grupos |
| Punto-biserial ($r_{pb}$) | Categórica binaria y numérica | -1 a 1 | Sí, depende de la codificación | Diferencia estandarizada entre dos grupos expresada como correlación |
| Spearman ($\rho_s$) | Ordinales o numéricas con relación monótona | -1 a 1 | Sí | Coincidencia entre los órdenes de ambas variables |

La diferencia esencial está en la pregunta analítica. Eta cuadrada y punto-biserial se enfocan en una variable numérica comparada entre grupos. Eta cuadrada es más general porque admite tres o más categorías, pero no señala dirección. Punto-biserial se reserva para dos categorías y resume si el grupo codificado como 1 se asocia con valores mayores o menores de la respuesta.

Spearman no compara grupos nominales. Su utilidad aparece cuando ambas variables pueden ordenarse y el interés se centra en una tendencia creciente o decreciente. Por ello, no sería apropiado usar Spearman para categorías sin orden, como carrera universitaria o tipo de vivienda.

## 1.9. Conclusión

Eta cuadrada, la correlación punto-biserial y la correlación de Spearman permiten medir asociación respetando tipos de datos distintos. Eta cuadrada es apropiada para resumir cuánto varía una respuesta numérica entre categorías, especialmente en comparaciones con más de dos grupos. La correlación punto-biserial es la alternativa específica para una variable binaria y una numérica; su signo facilita identificar la dirección de la diferencia, siempre que la codificación se informe. Spearman aprovecha el orden de las observaciones y es una opción adecuada cuando las variables son ordinales o cuando la relación numérica es monótona, aunque no sea lineal.

La elección no debe basarse solo en una fórmula. Es necesario revisar el tipo de variables, la forma del patrón observado, los tamaños de los grupos, los valores atípicos y los supuestos necesarios para la inferencia. Interpretadas junto con gráficos, medidas descriptivas e información del diseño, estas tres medidas proporcionan una descripción clara y coherente de la asociación entre variables.

## 1.10. Referencias

1. Levine, T. R., y Hullett, C. R. (2002). *Eta squared, partial eta squared, and misreporting of effect size in communication research*. Human Communication Research, 28(4), 612-625. [https://doi.org/10.1111/j.1468-2958.2002.tb00828.x](https://doi.org/10.1111/j.1468-2958.2002.tb00828.x).
2. Lakens, D. (2013). *Calculating and reporting effect sizes to facilitate cumulative science: A practical primer for t-tests and ANOVAs*. Frontiers in Psychology, 4, 863. [https://doi.org/10.3389/fpsyg.2013.00863](https://doi.org/10.3389/fpsyg.2013.00863).
3. SciPy. *Point-biserial correlation coefficient*. Documentación oficial. [https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.pointbiserialr.html](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.pointbiserialr.html).
4. SciPy. *Spearman correlation coefficient*. Documentación oficial. [https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.spearmanr.html](https://docs.scipy.org/doc/scipy/reference/generated/scipy.stats.spearmanr.html).
5. Spearman, C. (1904). *The proof and measurement of association between two things*. The American Journal of Psychology, 15(1), 72-101. [https://doi.org/10.2307/1412159](https://doi.org/10.2307/1412159).
6. `effectsize`. *Eta-squared and other effect sizes for ANOVA*. Documentación de CRAN. [https://search.r-project.org/CRAN/refmans/effectsize/html/eta_squared.html](https://search.r-project.org/CRAN/refmans/effectsize/html/eta_squared.html).
