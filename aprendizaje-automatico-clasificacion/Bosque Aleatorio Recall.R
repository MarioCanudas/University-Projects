# ==============================================================================
# Título: Clasificación Binaria con Random Forest y Grid Search para Recall en R
# Descripción: Script para entrenar un modelo Random Forest, configurar una
#              cuadrícula de hiperparámetros optimizada para Recall, y evaluar
#              el rendimiento utilizando tanto validación cruzada como el error OOB.
# ==============================================================================

# 1. Carga de librerías necesarias
library(randomForest)
library(caret)
library(pROC) # Opcional, útil para curvas ROC si se requiere

# 2. Preparación de los datos de ejemplo (Clasificación Binaria)
# Usaremos el conjunto de datos 'TwoClassSim' o crearemos un dataset sintético reproducible
set.seed(42)
datos_simulados <- twoClassSim(n = 1000, intercept = -10) 
# La variable de respuesta 'Class' tiene dos niveles: 'Class1' y 'Class2'

# Verificamos la estructura de los datos
str(datos_simulados)

# 3. Configuración del entrenamiento con Caret (Grid Search y optimización de Recall)
# Definimos el control de entrenamiento: Validación cruzada de 5 particiones (5-fold CV)
control_entrenamiento <- trainControl(
  method = "cv",
  number = 5,
  classProbs = TRUE,                  # Necesario para calcular probabilidades y métricas como Recall/ROC
  summaryFunction = twoClassSummary,  # Proporciona métricas estándar para dos clases (Sensitividad/Recall, Especificidad, ROC)
  savePredictions = "final"
)

# 4. Definición de la cuadrícula de hiperparámetros (Grid Search)
# Para Random Forest en el paquete randomForest/caret, el hiperparámetro principal es 'mtry'
# (número de variables candidatas en cada división de los nodos).
grid_hiperparametros <- expand.grid(
  mtry = c(2, 4, 6, 8) # Probamos diferentes valores de variables por nodo
)

cat("Iniciando la búsqueda de hiperparámetros optimizada para Recall...\n")

# 5. Entrenamiento del modelo Random Forest
# Nota: La función train() de caret optimiza iterativamente según la métrica elegida (en este caso, "Sens" que equivale a Recall para la clase positiva).
modelo_rf_grid <- train(
  Class ~ ., 
  data = datos_simulados,
  method = "rf",
  metric = "Sens",             # Seleccionamos Sensibilidad (Recall) como métrica objetivo
  tuneGrid = grid_hiperparametros,
  trControl = control_entrenamiento,
  ntree = 500                  # Número de árboles en el bosque
)

# Mostramos los resultados del Grid Search
print(modelo_rf_grid)

# ==============================================================================
# 6. Extracción y Análisis del Modelo y Medida OOB (Out-Of-Bag)
# ==============================================================================

# Para ver el error OOB nativo del mejor modelo entrenado, accedemos al objeto subyacente de randomForest:
mejor_modelo_rf <- modelo_rf_grid$finalModel

cat("\n--- Resumen del Error OOB (Out-Of-Bag) Nativo ---\n")
print(mejor_modelo_rf)

# ¿Cómo se calcula el Recall y el Error OOB en este contexto?
# 
# A. Cálculo del Error OOB en Clasificación Binaria:
# 1. Muestreo Bootstrap: Cada árbol se construye con una muestra aleatoria (con reemplazo) 
#    de los datos originales. Aproximadamente el 36.8% de las observaciones quedan 
#    fuera de esta muestra (datos Out-Of-Bag o OOB) para cada árbol.
# 2. Predicción Ciega: Para cada instancia del dataset, el algoritmo recopila únicamente 
#    los árboles en los cuales dicha instancia fue OOB (es decir, árboles que jamás la vieron 
#    durante su entrenamiento).
# 3. Votación y Matriz de Confusión OOB: Se combinan las predicciones ciegas de todos los 
#    registros para construir una matriz de confusión global OOB. El error OOB general 
#    representa la proporción de clasificaciones incorrectas frente al total de muestras.
#
# B. Cálculo de la Métrica Recall (Sensibilidad):
# El Recall mide la capacidad del modelo para identificar correctamente las instancias 
# positivas reales:
#                 Recall = Veritivos Positivos (TP) / (Veritivos Positivos (TP) + Falsos Negativos (FN))
# En caret (con 'twoClassSummary'), la métrica "Sens" evalúa exactamente esta proporción 
# utilizando las probabilidades estimadas y el umbral de decisión.

# 7. Predicciones con el modelo optimizado en nuevos datos (o conjunto de prueba)
predicciones <- predict(modelo_rf_grid, newdata = datos_simulados)

# Matriz de confusión final en el conjunto de entrenamiento/validación
matriz_confusion <- confusionMatrix(predicciones, datos_simulados$Class, positive = "Class1")
print(matriz_confusion)

# Cambio de Umbral

# 1. Obtener las probabilidades predichas en lugar de las clases directas
# Usamos type = "prob" para extraer las probabilidades de cada clase
probabilidades <- predict(modelo_rf_grid, newdata = datos_simulados, type = "prob")

# El objeto 'probabilidades' es un data frame con dos columnas: 
# la probabilidad de 'Class1' y la probabilidad de 'Class2'.
# Asumiremos que 'Class1' es nuestra clase de interés (la clase positiva para el Recall).

# 2. Definir un nuevo umbral de decisión
# Reducir el umbral (ej. de 0.5 a 0.3) hace que el modelo sea más sensible, 
# aumentando el Recall (verdaderos positivos), aunque puede aumentar los falsos positivos.
nuevo_umbral <- 0.3

# 3. Aplicar el nuevo umbral para reclasificar las observaciones
predicciones_umbral <- ifelse(probabilidades$Class1 >= nuevo_umbral, "Class1", "Class2")

# Convertir el vector resultante en un factor con los mismos niveles que la variable original
predicciones_umbral <- factor(predicciones_umbral, levels = levels(datos_simulados$Class))

# 4. Evaluar el nuevo rendimiento con la matriz de confusión
matriz_nuevo_umbral <- confusionMatrix(predicciones_umbral, datos_simulados$Class, positive = "Class1")
print(matriz_nuevo_umbral)

# Selección del Umbral Optimo

library(pROC)

# Generar la curva ROC
curva_roc <- roc(datos_simulados$Class, probabilidades$Class1)
curva_roc_plot <- plot(curva_roc, main = "Curva ROC para Random Forest", col = "blue", lwd = 2)

# Calcular el umbral óptimo basado en el índice de Youden (Maximiza Sensibilidad + Especificidad - 1)
umbral_optimo <- coords(curva_roc, "best", ret = "threshold", best.method = "youden")$threshold

cat("El umbral óptimo calculado es:", umbral_optimo, "\n")

# Aplicar este umbral óptimo automáticamente
predicciones_optimas <- factor(
  ifelse(probabilidades$Class1 >= umbral_optimo, "Class1", "Class2"), 
  levels = levels(datos_simulados$Class)
)

# Evaluar
confusionMatrix(predicciones_optimas, datos_simulados$Class, positive = "Class1")
