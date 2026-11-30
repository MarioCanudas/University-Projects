# =====================================================================
# Regresión Logística con Validación Cruzada (Ridge, Lasso y Elastic Net)
# Dataset: Framingham
# Variable dependiente: TenYearCHD
# =====================================================================

library(ISLR2)
library(caret)
library(pROC)
library(dplyr)
library(glmnet)

# ---------------------------------------------------------------------
# 1. Funciones auxiliares
# ---------------------------------------------------------------------

resultados_cv <- function(modelo_cv) {
  if (!inherits(modelo_cv, "cv.glmnet")) {
    stop("El objeto proporcionado debe ser un modelo generado por cv.glmnet()")
  }
  
  df_resultados <- data.frame(
    lambda         = modelo_cv$lambda,
    auc_promedio   = modelo_cv$cvm,
    error_estandar = modelo_cv$cvsd,
    auc_lower      = modelo_cv$cvlo,
    auc_upper      = modelo_cv$cvup,
    es_min         = modelo_cv$lambda == modelo_cv$lambda.min,
    es_1se         = modelo_cv$lambda == modelo_cv$lambda.1se
  )
  
  df_ordenado <- df_resultados[order(df_resultados$auc_promedio, decreasing = TRUE), ]
  rownames(df_ordenado) <- NULL
  return(df_ordenado)
}

evaluar_glmnet <- function(modelo, X, y, threshold = 0.5, s = "lambda.min") {
  # 1. Predicción de probabilidades
  if (inherits(modelo, "cv.glmnet")) {
    probs <- predict(modelo, newx = X, s = s, type = "response")
  } else {
    probs <- predict(modelo, newx = X, type = "response")
  }
  
  # 2. Convertir y a vector numérico 0 y 1 si viene como factor
  if (is.factor(y)) {
    y_num <- ifelse(y %in% c("Si", "1", 1), 1, 0)
  } else {
    y_num <- y
  }
  
  # 3. Clasificación según el umbral
  preds <- ifelse(probs > threshold, 1, 0)
  
  # 4. Asegurar matriz 2x2 con niveles c(0, 1)
  preds_f <- factor(preds, levels = c(0, 1))
  y_f     <- factor(y_num, levels = c(0, 1))
  
  matriz_conf <- table(Predicho = preds_f, Real = y_f)
  
  TN <- matriz_conf[1, 1]
  FP <- matriz_conf[2, 1]
  FN <- matriz_conf[1, 2]
  TP <- matriz_conf[2, 2]
  
  sensibilidad  <- ifelse((TP + FN) > 0, TP / (TP + FN), NA)
  especificidad <- ifelse((TN + FP) > 0, TN / (TN + FP), NA)
  precision     <- ifelse((TP + FP) > 0, TP / (TP + FP), NA)
  recall        <- sensibilidad
  f1_score      <- ifelse(!is.na(precision) && !is.na(recall) && (precision + recall) > 0,
                          2 * (precision * recall) / (precision + recall), NA)
  exactitud     <- (TP + TN) / sum(matriz_conf)
  
  cat("===========================================\n")
  cat("     MATRIZ DE CONFUSIÓN Y MÉTRICAS        \n")
  cat("===========================================\n\n")
  print(matriz_conf)
  cat("\n-------------------------------------------\n")
  cat(sprintf(" Umbral de decisión (Threshold) : %.2f\n", threshold))
  cat(sprintf(" Valor de Lambda                : %s\n", as.character(s)))
  cat("-------------------------------------------\n")
  cat(sprintf(" Exactitud (Accuracy)           : %.4f\n", exactitud))
  cat(sprintf(" Sensibilidad (Recall)          : %.4f\n", sensibilidad))
  cat(sprintf(" Especificidad                  : %.4f\n", especificidad))
  cat(sprintf(" Precisión (Precision / PPV)   : %.4f\n", precision))
  cat(sprintf(" F1 Score                       : %.4f\n", f1_score))
  cat("===========================================\n")
  
  invisible(list(
    matriz_confusion = matriz_conf,
    exactitud        = exactitud,
    sensibilidad     = sensibilidad,
    especificidad    = especificidad,
    precision        = precision,
    recall           = recall,
    f1_score         = f1_score
  ))
}

# ---------------------------------------------------------------------
# 2. Cargar y preparar el dataset
# ---------------------------------------------------------------------
data <- read.csv("framingham.csv")
data <- na.omit(data)

categorical <- c("male", "education", "currentSmoker", "BPMeds", 
                 "prevalentStroke", "prevalentHyp", "diabetes")

for (col in categorical) {
  data[[col]] <- as.factor(data[[col]])
}

# Matriz X numérica con variables dummy (excluyendo el intercepto)
X <- model.matrix(TenYearCHD ~ . - 1, data = data)

# Vector binario de respuesta (0 o 1)
y <- data$TenYearCHD

k <- 10

# --------------------------------------------------
# A. REGRESIÓN LOGÍSTICA LASSO (alpha = 1)
# --------------------------------------------------
set.seed(33)
modelo.lasso <- cv.glmnet(X, y, family = "binomial", alpha = 1, nfolds = k, type.measure = "auc")
resultados.lasso <- resultados_cv(modelo.lasso)
head(resultados.lasso)

evaluar_glmnet(modelo.lasso, X, y)

# --------------------------------------------------
# B. REGRESIÓN LOGÍSTICA RIDGE (alpha = 0)
# --------------------------------------------------
set.seed(33)
modelo.ridge <- cv.glmnet(X, y, family = "binomial", alpha = 0, nfolds = k, type.measure = "auc")
resultados.ridge <- resultados_cv(modelo.ridge)
head(resultados.ridge)

evaluar_glmnet(modelo.ridge, X, y)

# --------------------------------------------------
# C. REGRESIÓN LOGÍSTICA ELASTIC NET (alpha = 0.5)
# --------------------------------------------------
set.seed(33)
modelo.en <- cv.glmnet(X, y, family = "binomial", alpha = 0.5, nfolds = k, type.measure = "auc")
resultados.en <- resultados_cv(modelo.en)
head(resultados.en)

evaluar_glmnet(modelo.en, X, y)