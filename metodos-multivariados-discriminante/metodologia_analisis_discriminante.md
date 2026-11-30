# Metodología del análisis discriminante

## Objetivo general

El objetivo es evaluar si las categorías de riesgo `Bajo`, `Medio` y `Alto` asignadas por la aseguradora son estadísticamente consistentes con las características observadas de los asegurados. Para ello se aplican dos técnicas de análisis discriminante:

- Análisis discriminante lineal (LDA).
- Análisis discriminante cuadrático (QDA).

Ambos métodos utilizan el mismo conjunto de variables explicativas, que incluye `Prima Anual MXN`.

## 1. Importación de librerías

Se importan las librerías necesarias para cargar, transformar, analizar y visualizar los datos:

- `pandas` para manipular la base de datos.
- `numpy` para realizar operaciones numéricas.
- `matplotlib` y `seaborn` para elaborar gráficos.
- `pingouin` para aplicar pruebas estadísticas multivariadas.
- `scikit-learn` para construir los modelos discriminantes, realizar la validación cruzada y calcular las métricas.

## 2. Carga y revisión inicial de los datos

Se carga la hoja `Base_Datos_Polizas` del archivo de Excel. Después se revisa la estructura de la base mediante información general y estadísticos descriptivos.

También se cuentan las observaciones de cada categoría de `Nivel Riesgo`, que es la variable respuesta del análisis. Esta variable contiene los grupos que se intentarán reproducir mediante las características de los asegurados.

## 3. Transformación de la variable deducible

La variable `Deducible Porcentaje` se divide entre 100 para expresarla como una proporción en lugar de un porcentaje entero.

Esta transformación facilita la interpretación numérica de la variable y mantiene una escala coherente para el análisis posterior.

## 4. Análisis exploratorio por nivel de riesgo

Se seleccionan las variables relacionadas con el asegurado, el vehículo, los siniestros, el comportamiento de conducción, el crédito, el deducible y la prima.

Para cada nivel de riesgo se calculan:

- Media.
- Desviación estándar.
- Mínimo.
- Mediana.
- Máximo.

Esto permite identificar diferencias descriptivas entre los grupos y observar si las categorías de riesgo tienen perfiles estadísticos distintos.

## 5. Comparación gráfica de los grupos

Se elaboran diagramas de caja para cada variable, agrupando las observaciones por `Nivel Riesgo`.

Los diagramas permiten comparar la distribución, dispersión, posición central y posibles valores atípicos de cada variable entre los niveles `Bajo`, `Medio` y `Alto`.

Esta etapa sirve como una primera aproximación visual a la capacidad de las variables para separar los grupos.

## 6. Análisis de correlaciones

Se calcula la matriz de correlaciones entre las variables numéricas y se representa mediante un mapa de calor.

El propósito es detectar relaciones lineales fuertes entre las variables explicativas. Las correlaciones elevadas pueden indicar información redundante y causar problemas de multicolinealidad.

## 7. Tratamiento de la correlación entre edad y años de licencia

Se analiza con mayor detalle la relación entre `Edad Asegurado` y `Años Licencia`, tanto para toda la base como dentro de cada nivel de riesgo.

La correlación observada es muy elevada. Por esta razón, se decide excluir `Edad Asegurado` y conservar `Años Licencia`.

La eliminación de una de las dos variables evita introducir información redundante en las matrices de covarianzas utilizadas por LDA y QDA. Se conserva `Años Licencia` porque representa directamente la experiencia del conductor.

## 8. Verificación de la normalidad multivariada

Se aplica la prueba de Henze-Zirkler para cada nivel de riesgo.

La prueba evalúa si el conjunto de variables presenta una distribución normal multivariada dentro de cada grupo. Este supuesto es relevante para el análisis discriminante clásico.

Los resultados del notebook indican que no se cumple la normalidad multivariada en los grupos analizados. Por ello, los resultados de LDA y QDA deben interpretarse como procedimientos de clasificación y no como una aplicación bajo cumplimiento perfecto de todos los supuestos teóricos.

## 9. Verificación de la igualdad de matrices de covarianza

Se aplica la prueba M de Box para evaluar si los grupos tienen matrices de varianza-covarianza iguales.

También se realiza una versión basada en permutaciones Monte Carlo. Para ello:

1. Se construyen los grupos de observaciones.
2. Se centran las observaciones dentro de cada grupo.
3. Se calcula el estadístico M de Box observado.
4. Se mezclan aleatoriamente las observaciones y se forman nuevamente grupos con los mismos tamaños originales.
5. Se calcula el estadístico para cada permutación.
6. Se obtiene un valor p comparando los estadísticos simulados con el estadístico observado.

Los resultados indican que no se cumple la igualdad de las matrices de covarianza. Esta conclusión justifica evaluar tanto LDA, que utiliza una estructura de covarianza común, como QDA, que permite una matriz de covarianza distinta para cada grupo.

## 10. Definición de las variables del modelo

Se utiliza un único conjunto de variables explicativas:

- `Años Licencia`.
- `Valor Vehículo MXN`.
- `Siniestros Ultimos 3 Añios`.
- `Kilometraje Anual`.
- `Puntaje Crediticio`.
- `Deducible Porcentaje`.
- `Prima Anual MXN`.

La variable respuesta es `Nivel Riesgo`.

## 11. Configuración de la validación cruzada

Se utiliza una validación cruzada estratificada de diez particiones mediante `StratifiedKFold`.

La estratificación conserva aproximadamente la misma proporción de las categorías `Bajo`, `Medio` y `Alto` en cada partición. Además, se mezclan las observaciones antes de formar las particiones y se fija `random_state=42` para que los resultados sean reproducibles.

No se realiza una división única entre entrenamiento y prueba. En su lugar, cada observación se evalúa como parte de una partición que no fue utilizada para entrenar el modelo que genera su predicción.

## 12. Construcción del modelo LDA

Se construye un único modelo de análisis discriminante lineal. El modelo se integra en un pipeline que primero estandariza las variables mediante `StandardScaler` y después aplica `LinearDiscriminantAnalysis`.

La estandarización se realiza dentro del pipeline de cada partición. De esta manera, los parámetros de escala se calculan únicamente con las observaciones utilizadas para entrenar en cada iteración de la validación cruzada.

## 13. Construcción del modelo QDA

Se construye un único modelo de análisis discriminante cuadrático. Al igual que en LDA, utiliza un pipeline con estandarización y posteriormente aplica `QuadraticDiscriminantAnalysis`.

La diferencia principal es que QDA permite que cada categoría tenga su propia matriz de covarianza, mientras que LDA supone una matriz de covarianza común para todos los grupos.

## 14. Generación de predicciones out-of-fold

Se utiliza `cross_val_predict` para generar las predicciones out-of-fold de LDA y QDA:

- `pred_lda`.
- `pred_qda`.

Cada predicción es out-of-fold porque la observación evaluada no fue utilizada para entrenar el modelo que la predice. Esto permite obtener predicciones fuera de muestra para todas las observaciones mediante las diez particiones de la validación cruzada.

Las dos series de predicciones se reúnen en una tabla junto con el nivel de riesgo original para facilitar su comparación.

## 15. Construcción de las matrices de confusión

Se selecciona el orden de categorías `Bajo`, `Medio` y `Alto` para que las matrices sean comparables.

Las matrices de confusión finales se construyen para LDA y QDA.

En cada matriz, las filas representan la categoría real y las columnas representan la categoría predicha. La diagonal contiene las clasificaciones correctas y las celdas fuera de la diagonal muestran los errores de clasificación.

Las matrices utilizan las predicciones out-of-fold y no predicciones generadas sobre los mismos datos usados para entrenar.

## 16. Cálculo del reporte de clasificación

Se utiliza `classification_report` para obtener, tanto para LDA como para QDA:

- Precisión (`precision`).
- Sensibilidad o tasa de verdaderos positivos (`recall`).
- Medida F1 por categoría.
- Número de observaciones de cada categoría (`support`).
- Promedio macro.
- Promedio ponderado.

Estas medidas permiten analizar el comportamiento del modelo por nivel de riesgo y no únicamente mediante una medida global.

## 17. Cálculo de accuracy y medidas F1

Se construye una tabla resumen con las siguientes métricas para LDA y QDA:

- `Accuracy`: proporción total de clasificaciones correctas.
- `F1 Macro`: promedio simple del F1 de las tres categorías.
- `F1 Weighted`: promedio del F1 ponderado por el número de observaciones de cada categoría.

Todas las métricas se calculan comparando `Nivel Riesgo` con las predicciones out-of-fold correspondientes.

## 18. Interpretación de los resultados

Los resultados permiten evaluar la consistencia estadística de las categorías asignadas por la aseguradora con respecto a las variables observadas.

Una elevada capacidad de clasificación indica que los grupos tienen perfiles diferenciados en el espacio de variables utilizado. Sin embargo, esto no demuestra por sí solo que las categorías representen el riesgo actuarial real de los asegurados.

Para validar la calidad actuarial de la clasificación sería necesario incorporar información observada sobre siniestralidad, frecuencia y severidad de los reclamos.

## 19. Conclusión metodológica

El procedimiento completo combina análisis exploratorio, revisión de supuestos, reducción de redundancia entre variables, aplicación de LDA y QDA, y evaluación mediante predicciones out-of-fold.

El uso de predicciones out-of-fold permite calcular matrices de confusión, reportes y métricas con observaciones que no fueron utilizadas para entrenar el modelo que las predice. Por esta razón, la evaluación representa de mejor manera el desempeño fuera de muestra dentro de la base analizada.

Finalmente, las matrices de confusión, los reportes de clasificación y las métricas permiten valorar la correspondencia entre la clasificación original y las predicciones out-of-fold de ambos modelos.
