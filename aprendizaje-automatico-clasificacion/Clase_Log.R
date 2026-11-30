# =====================================================================
# Regresión Logística Regularizada con Validación Cruzada Estratificada
# Dataset: South African Heart Disease
# Variable dependiente: chd (0 = no enfermedad coronaria, 1 = sí)
# Métodos: Ridge, Lasso y Elastic Net
# =====================================================================

# ---------------------------------------------------------------------
# 1. Librerías necesarias
# ---------------------------------------------------------------------
library(ISLR2)
library(caret)
library(glmnet)
library(pROC)
library(dplyr)

?cv.glmnet
# ---------------------------------------------------------------------
# 2. Cargar y preparar el dataset
# ---------------------------------------------------------------------
# Alternativa si no está disponible en tu versión de ISLR2:
url <- "https://web.stanford.edu/~hastie/ElemStatLearn/datasets/SAheart.data"
SAheart <- read.csv(url, row.names = 1)

SAheart$famhist <- factor(SAheart$famhist)
SAheart$chd <- factor(SAheart$chd, levels = c(0, 1), labels = c("No", "Si"))

cat("===== Distribución de la variable respuesta =====\n")
print(round(prop.table(table(SAheart$chd)), 3))

# ---------------------------------------------------------------------
# 3. Matriz de diseño (glmnet requiere matrices numéricas)
# ---------------------------------------------------------------------
X <- model.matrix(
  chd ~ sbp + tobacco + ldl + adiposity + famhist +
    typea + obesity + alcohol + age,
  data = SAheart
)[, -1]                       # se excluye el intercepto (glmnet lo agrega solo)

y <- SAheart$chd              # factor "No"/"Si"
y_num <- ifelse(y == "Si", 1, 0)

# ---------------------------------------------------------------------
# 4. Creación ÚNICA de folds estratificados (k = 5)
#    Se usan los MISMOS folds en Ridge, Lasso y Elastic Net
# ---------------------------------------------------------------------
set.seed(123)
k <- 5

# Para cv.glmnet: necesita un vector "foldid" (un numero de fold por
# observacion), NO una lista de indices de entrenamiento.
# createFolds(..., list = FALSE) devuelve directamente ese vector,
# y estratifica automaticamente al recibir un factor en 'y'.
foldid_estratificado <- createFolds(y, k = k, list = FALSE) # necesitamos la estratificacion

# Para caret::train: se necesita una lista con los INDICES DE
# ENTRENAMIENTO de cada fold. Se construye a partir del mismo foldid,
# para garantizar consistencia total entre cv.glmnet y caret.
indices_entrenamiento <- lapply(1:k, function(i) which(foldid_estratificado != i))
names(indices_entrenamiento) <- paste0("Fold", 1:k)

# --- Verificación de la estratificación ---
cat("\n===== Verificación de estratificación por fold =====\n")
for (i in 1:k) {
  idx_test <- which(foldid_estratificado == i)
  prop_fold <- prop.table(table(y[idx_test]))
  cat(sprintf("Fold %d (test, n=%d) - Prop. 'Si': %.3f\n",
              i, length(idx_test), prop_fold["Si"]))
}
cat(sprintf("Referencia (dataset completo) - Prop. 'Si': %.3f\n",
            prop.table(table(y))["Si"]))



# ---------------------------------------------------------------------
# 5. RIDGE (alpha = 0) con folds estratificados
# ---------------------------------------------------------------------

my_grid <- 10^seq(-4,1)
cv_ridge <- cv.glmnet(
  X, y_num,
  family = "binomial",
  alpha = 0,
  lambda = my_grid,
  type.measure = "auc",
  foldid = foldid_estratificado        # <-- folds estratificados
)

cat("\n===== RIDGE (CV estratificada) =====\n")
cat("Lambda min:", cv_ridge$lambda.min, "\n")
cat("Lambda 1se:", cv_ridge$lambda.1se, "\n")
cat("AUC promedio (CV) en lambda.min:", max(cv_ridge$cvm), "\n")

plot(cv_ridge, main = "Ridge: AUC vs log(lambda) [CV Estratificada]")

# ---------------------------------------------------------------------
# 6. LASSO (alpha = 1) con LOS MISMOS folds estratificados
# ---------------------------------------------------------------------
cv_lasso <- cv.glmnet(
  X, y_num,
  family = "binomial",
  alpha = 1,
  type.measure = "auc",
  foldid = foldid_estratificado        # <-- mismos folds que Ridge
)

cat("\n===== LASSO (CV estratificada) =====\n")
cat("Lambda min:", cv_lasso$lambda.min, "\n")
cat("Lambda 1se:", cv_lasso$lambda.1se, "\n")
cat("AUC promedio (CV) en lambda.min:", max(cv_lasso$cvm), "\n")

plot(cv_lasso, main = "Lasso: AUC vs log(lambda) [CV Estratificada]")

coef_lasso <- coef(cv_lasso, s = "lambda.min")
cat("\nCoeficientes Lasso (lambda.min):\n")
print(coef_lasso)

# ---------------------------------------------------------------------
# 7. ELASTIC NET: búsqueda conjunta de alpha y lambda (vía caret)
#    usando LOS MISMOS folds estratificados (argumento `index`)
# ---------------------------------------------------------------------
control_cv <- trainControl(
  method = "cv",
  index = indices_entrenamiento,       # <-- mismos folds que Ridge/Lasso
  classProbs = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

grid_en <- expand.grid(
  alpha  = seq(0, 1, by = 0.1),
  lambda = 10^seq(-4, 1, length.out = 50)
)

modelo_en_cv <- train(
  chd ~ sbp + tobacco + ldl + adiposity + famhist +
    typea + obesity + alcohol + age,
  data = SAheart,
  method = "glmnet",
  family = "binomial",
  trControl = control_cv,
  tuneGrid = grid_en,
  metric = "ROC"
)

cat("\n===== ELASTIC NET (CV estratificada, busqueda alpha y lambda) =====\n")
print(modelo_en_cv$bestTune)

plot(modelo_en_cv, main = "Elastic Net: AUC vs lambda, por alpha [CV Estratificada]")

# ---------------------------------------------------------------------
# 8. Comparación de desempeño (CV estratificada) entre los tres métodos
# ---------------------------------------------------------------------
resumen_en <- modelo_en_cv$resample

tabla_comparativa <- data.frame(
  Metodo = c("Ridge", "Lasso", "Elastic Net"),
  Alpha  = c(0, 1, modelo_en_cv$bestTune$alpha),
  Lambda_optimo = c(cv_ridge$lambda.min, cv_lasso$lambda.min,
                    modelo_en_cv$bestTune$lambda),
  AUC_CV = c(max(cv_ridge$cvm), max(cv_lasso$cvm), max(resumen_en$ROC))
)
cat("\n===== Comparación de métodos (mismos folds estratificados) =====\n")
print(tabla_comparativa)

# ---------------------------------------------------------------------
# 9. Matriz de confusión y métricas del mejor modelo (Elastic Net)
# ---------------------------------------------------------------------
predicciones_cv <- modelo_en_cv$pred

predicciones_mejor <- predicciones_cv %>%
  filter(alpha == modelo_en_cv$bestTune$alpha,
         lambda == modelo_en_cv$bestTune$lambda)

matriz_confusion <- confusionMatrix(
  data = predicciones_mejor$pred,
  reference = predicciones_mejor$obs,
  positive = "Si"
)
print(matriz_confusion)

precision <- matriz_confusion$byClass["Precision"]
recall    <- matriz_confusion$byClass["Recall"]
f1_score  <- 2 * precision * recall / (precision + recall)
cat("\nF1-Score (Elastic Net, CV estratificada):", round(f1_score, 4), "\n")

roc_en <- roc(
  response  = predicciones_mejor$obs,
  predictor = predicciones_mejor$Si,
  levels    = c("No", "Si")
)
plot(roc_en, main = "Curva ROC - Elastic Net [CV Estratificada]",
     col = "#B8860B", lwd = 2)
cat("AUC (CV estratificada, Elastic Net):", round(auc(roc_en), 4), "\n")

# =====================================================================
# 10. MODELO FINAL DE CLASIFICACIÓN (REGULARIZADO)
# =====================================================================
# Se usa Elastic Net con el (alpha, lambda) ganador de la CV
# estratificada, ajustado sobre el 100% de los datos disponibles.

alpha_final  <- modelo_en_cv$bestTune$alpha
lambda_final <- modelo_en_cv$bestTune$lambda

modelo_final <- glmnet(
  X, y_num,
  family = "binomial",
  alpha  = alpha_final,
  lambda = lambda_final
)

cat("\n===== MODELO FINAL REGULARIZADO =====\n")
cat("alpha =", alpha_final, " | lambda =", lambda_final, "\n\n")

coef_final <- coef(modelo_final)
cat("Coeficientes (log-odds):\n")
print(coef_final)

cat("\nOdds Ratios (exp(coeficientes)):\n")
or_final <- exp(as.matrix(coef_final))
print(round(or_final, 4))

variables_retenidas <- rownames(coef_final)[which(coef_final != 0)]
variables_retenidas <- setdiff(variables_retenidas, "(Intercept)")
cat("\nVariables retenidas por el modelo final:\n")
print(variables_retenidas)

# ---------------------------------------------------------------------
# 11. Función para clasificar nuevos pacientes con el modelo final
# ---------------------------------------------------------------------
clasificar_paciente_regularizado <- function(nuevos_datos, umbral = 0.5) {
  X_nuevo <- model.matrix(
    ~ sbp + tobacco + ldl + adiposity + famhist +
      typea + obesity + alcohol + age,
    data = nuevos_datos
  )[, -1]
  
  prob <- predict(modelo_final, newx = X_nuevo, type = "response")
  clase <- ifelse(prob >= umbral, "Si", "No")
  data.frame(nuevos_datos, prob_chd = round(as.numeric(prob), 4),
             clasificacion = clase)
}

paciente_ejemplo <- data.frame(
  sbp = 145, tobacco = 5, ldl = 5.5, adiposity = 25,
  famhist = factor("Present", levels = levels(SAheart$famhist)),
  typea = 55, obesity = 28, alcohol = 10, age = 50
)

cat("\n----- Clasificación de paciente de ejemplo (modelo regularizado) -----\n")
print(clasificar_paciente_regularizado(paciente_ejemplo))

# ---------------------------------------------------------------------
# 12. Comparación final: GLM clásico vs. Elastic Net (mismos folds)
# ---------------------------------------------------------------------
modelo_glm_clasico <- glm(
  chd ~ sbp + tobacco + ldl + adiposity + famhist +
    typea + obesity + alcohol + age,
  data = SAheart, family = binomial
)

comparacion_coef <- data.frame(
  Variable = names(coef(modelo_glm_clasico)),
  GLM_clasico = round(coef(modelo_glm_clasico), 4),
  Elastic_Net = round(as.numeric(coef_final), 4)
)
cat("\n===== Comparación: GLM clásico vs. Elastic Net (regularizado) =====\n")
print(comparacion_coef)

