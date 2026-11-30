# =====================================================================
# Regresión Logística con Validación Cruzada Estratificada
# Dataset: South African Heart Disease
# Variable dependiente: chd (0 = no enfermedad coronaria, 1 = sí)
# =====================================================================

# ---------------------------------------------------------------------
# 1. Librerías necesarias
# ---------------------------------------------------------------------
library(ISLR2)
library(caret)
library(pROC)
library(dplyr)

# ---------------------------------------------------------------------
# 2. Cargar y preparar el dataset
# ---------------------------------------------------------------------
# data("SAheart", package = "ISLR2")
# Alternativa si no está disponible en tu versión de ISLR2:
# url <- "https://web.stanford.edu/~hastie/ElemStatLearn/datasets/SAheart.data"
SAheart <- read.csv("SAheart.csv")

SAheart$famhist <- factor(SAheart$famhist)
SAheart$chd <- factor(SAheart$chd, levels = c(0, 1), labels = c("No", "Si"))

str(SAheart)

# Verificar el desbalance de clases (justifica la estratificación)
cat("===== Distribución de la variable respuesta =====\n")
print(table(SAheart$chd))
print(round(prop.table(table(SAheart$chd)), 3))

# ---------------------------------------------------------------------
# 3. Creación EXPLÍCITA de folds estratificados (k = 5)
# ---------------------------------------------------------------------
set.seed(123)

k <- 5

# createFolds() con una variable factor estratifica automáticamente:
# reparte las observaciones de modo que cada fold mantenga
# aproximadamente la misma proporción de "No"/"Si" que el dataset completo.
#
# returnTrain = TRUE  ->  cada elemento de la lista contiene los ÍNDICES
#                         DE ENTRENAMIENTO (no los de prueba) para ese fold
indices_entrenamiento <- createFolds(
  y = SAheart$chd,
  k = k,
  returnTrain = TRUE
)

# --- Verificación de que la estratificación funcionó ---
cat("\n===== Verificación de estratificación por fold =====\n")
for (i in seq_along(indices_entrenamiento)) {
  idx_test <- setdiff(seq_len(nrow(SAheart)), indices_entrenamiento[[i]])
  prop_fold <- prop.table(table(SAheart$chd[idx_test]))
  cat(sprintf("Fold %d (test, n=%d) - Prop. 'Si': %.3f\n",
              i, length(idx_test), prop_fold["Si"]))
}
cat(sprintf("Referencia (dataset completo) - Prop. 'Si': %.3f\n",
            prop.table(table(SAheart$chd))["Si"]))

# ---------------------------------------------------------------------
# 4. Configurar el control de entrenamiento usando ESTOS folds
# ---------------------------------------------------------------------
# El argumento `index` fuerza a caret a usar EXACTAMENTE los folds
# estratificados que acabamos de crear, en lugar de generar otros
# internamente. Esto garantiza reproducibilidad total.
control_cv <- trainControl(
  method = "cv",
  index = indices_entrenamiento,     # <-- folds estratificados explícitos
  classProbs = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

# ---------------------------------------------------------------------
# 5. Ajuste del modelo de regresión logística vía CV estratificada
# ---------------------------------------------------------------------
modelo_cv <- train(
  chd ~ sbp + tobacco + ldl + adiposity + famhist +
    typea + obesity + alcohol + age,
  data = SAheart,
  method = "glm",
  family = "binomial",
  trControl = control_cv,
  metric = "ROC"
)

# ---------------------------------------------------------------------
# 6. Resultados de la validación cruzada
# ---------------------------------------------------------------------
print(modelo_cv)

cat("\n===== Métricas por fold (CV estratificada, k=5) =====\n")
print(modelo_cv$resample)

cat("\n===== Desempeño estimado (promedio ± SD) =====\n")
cat("AUC:          ", round(mean(modelo_cv$resample$ROC), 4),
    " (SD:", round(sd(modelo_cv$resample$ROC), 4), ")\n")
cat("Sensibilidad: ", round(mean(modelo_cv$resample$Sens), 4),
    " (SD:", round(sd(modelo_cv$resample$Sens), 4), ")\n")
cat("Especificidad:", round(mean(modelo_cv$resample$Spec), 4),
    " (SD:", round(sd(modelo_cv$resample$Spec), 4), ")\n")

# ---------------------------------------------------------------------
# 7. Matriz de confusión agregada (predicciones de todos los folds)
# ---------------------------------------------------------------------
predicciones_cv <- modelo_cv$pred

matriz_confusion <- confusionMatrix(
  data = predicciones_cv$pred,
  reference = predicciones_cv$obs,
  positive = "Si"
)
print(matriz_confusion)

precision <- matriz_confusion$byClass["Precision"]
recall    <- matriz_confusion$byClass["Recall"]
f1_score  <- 2 * precision * recall / (precision + recall)
cat("\nF1-Score (agregado, CV estratificada):", round(f1_score, 4), "\n")

# ---------------------------------------------------------------------
# 8. Curva ROC
# ---------------------------------------------------------------------
roc_cv <- roc(
  response  = predicciones_cv$obs,
  predictor = predicciones_cv$Si,
  levels    = c("No", "Si")
)

plot(roc_cv, main = "Curva ROC - Validación Cruzada Estratificada (k=5)",
     col = "#1F3A66", lwd = 2)
cat("\nAUC (CV estratificada):", round(auc(roc_cv), 4), "\n")

boxplot(modelo_cv$resample$ROC,
        main = "AUC por Fold (Estratificado)",
        ylab = "AUC", col = "#DCE6F1")

# =====================================================================
# 9. MODELO FINAL DE CLASIFICACIÓN
# =====================================================================
# La CV estratificada anterior solo ESTIMA el desempeño esperado del
# proceso de modelado. El modelo final se reentrena con el 100% de
# los datos disponibles, ya que el desempeño ya fue reportado de forma
# honesta mediante la validación cruzada.

modelo_final <- glm(
  chd ~ sbp + tobacco + ldl + adiposity + famhist +
    typea + obesity + alcohol + age,
  data = SAheart,
  family = binomial(link = "logit")
)

cat("\n===== MODELO FINAL (ajustado con el 100% de los datos) =====\n")
summary(modelo_final)

# Odds ratios e intervalos de confianza al 95%
cat("\n----- Odds Ratios -----\n")
odds_ratios <- exp(coef(modelo_final))
print(round(odds_ratios, 4))

cat("\n----- Intervalos de Confianza (95%) para los OR -----\n")
ic_or <- exp(confint(modelo_final))
print(round(ic_or, 4))

# Tabla resumen: coeficiente, OR, IC 95%, p-value
tabla_resumen <- data.frame(
  Coeficiente = round(coef(modelo_final), 4),
  OR          = round(odds_ratios, 4),
  IC_95_inf   = round(ic_or[, 1], 4),
  IC_95_sup   = round(ic_or[, 2], 4),
  p_value     = round(summary(modelo_final)$coefficients[, 4], 4)
)
print(tabla_resumen)

# ---------------------------------------------------------------------
# 10. Función para clasificar nuevos pacientes con el modelo final
# ---------------------------------------------------------------------
clasificar_paciente <- function(nuevos_datos, umbral = 0.5) {
  prob <- predict(modelo_final, newdata = nuevos_datos, type = "response")
  clase <- ifelse(prob >= umbral, "Si", "No")
  data.frame(nuevos_datos, prob_chd = round(prob, 4), clasificacion = clase)
}

# Ejemplo de uso con un paciente hipotético
paciente_ejemplo <- data.frame(
  sbp = 145, tobacco = 5, ldl = 5.5, adiposity = 25,
  famhist = factor("Present", levels = levels(SAheart$famhist)),
  typea = 55, obesity = 28, alcohol = 10, age = 50
)

cat("\n----- Clasificación de paciente de ejemplo -----\n")
print(clasificar_paciente(paciente_ejemplo))