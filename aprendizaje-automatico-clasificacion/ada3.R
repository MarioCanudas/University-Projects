# ADA 3 - Aprendizaje automatico
library(randomForest)
library(caret)
library(pROC) 

set.seed(42)
data <- read.csv("framingham.csv")
sum(is.na(data))

data <- na.omit(data)
sum(is.na(data))

str(data)

categorical <- c("male", "education", "currentSmoker", "BPMeds", 
                 "prevalentStroke", "prevalentHyp", "diabetes")

for (col in categorical) {
  data[[col]] <- as.factor(data[[col]])
}
# Poner la clase positiva en el primer elemento de levels y labels
data$TenYearCHD <- factor(data$TenYearCHD, levels = c(1, 0), labels = c("Si", "No"))

cat("===== Distribución de la variable respuesta =====\n")
print(round(prop.table(table(data$TenYearCHD)), 5))

control_entrenamiento <- trainControl(
  method = "cv",
  number = 10,
  classProbs = TRUE,
  summaryFunction = twoClassSummary,  
  savePredictions = "final"
)

grid_hiperparametros <- expand.grid(
  mtry = c(2, 4, 6, 8, 10, 12, 14, 16)
)

cat("Iniciando la búsqueda de hiperparámetros optimizada para Recall...\n")

modelo_rf_grid <- train(
  TenYearCHD ~ .,
  data = data,
  method = "rf",
  metric = "Sens", # Seleccionamos Sensibilidad (Recall) como métrica objetivo
  tuneGrid = grid_hiperparametros,
  trControl = control_entrenamiento,
  ntree = 150
)

print(modelo_rf_grid)

mejor_modelo_rf <- modelo_rf_grid$finalModel

cat("\n--- Resumen del Error OOB (Out-Of-Bag) Nativo ---\n")
print(mejor_modelo_rf)

plot(mejor_modelo_rf, main = "Evolución del Error OOB")
legend(
  "right", 
  legend = c("Error OOB Global", "Clase 0 (Sin CHD)", "Clase 1 (Con CHD)"),
  col = c("black", "green", "red"),
  lty = c(1, 2, 2),
  bty = "n",
  cex = 0.8
)

# Probabilidades OOB: cada observacion se resume usando solamente los arboles
# para los que dicha observacion quedo fuera de la muestra bootstrap.
predicciones <- mejor_modelo_rf$predicted

confusionMatrix(
  data = predicciones,
  reference = data$TenYearCHD,
  positive = "Si"
)

probabilidades <- mejor_modelo_rf$votes

curva_roc <- roc(
  response  = data$TenYearCHD,
  predictor = probabilidades[, "Si"],
  levels    = c("No", "Si"),   # control, caso
  direction = "<",             # mayor P(Si) => más positivo
  quiet     = TRUE
)
curva_roc_plot <- plot(
  curva_roc, 
  main = "Curva ROC para Random Forest", 
  col = "blue", 
  lwd = 2
)

auc(curva_roc)

umbral_optimo <- coords(
  curva_roc, "best", ret = "threshold", 
  best.method = "youden"
)$threshold

cat("El umbral óptimo calculado es:", umbral_optimo, "\n")

predicciones_optimas <- factor(
  ifelse(probabilidades[, "Si"] >= umbral_optimo, "Si", "No"),
  levels = levels(data$TenYearCHD)
)

confusionMatrix(predicciones_optimas, data$TenYearCHD, positive = "Si")