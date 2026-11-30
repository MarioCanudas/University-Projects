# Instalar paquetes si es necesario
options(repos = c(CRAN = "https://cloud.r-project.org"))
paquetes <- c("caret", "adabag", "gbm", "xgboost", "pROC", "dplyr")
faltantes <- paquetes[!vapply(paquetes, requireNamespace, logical(1), quietly = TRUE)]
if (length(faltantes) > 0) install.packages(faltantes)

library(caret)
library(adabag)
library(gbm)
library(xgboost)
library(pROC)
library(dplyr)

# Preparacion de  Datos
data("GermanCredit", package = "caret")

datos <- GermanCredit

# Variable respuesta
datos$Class <- factor(datos$Class,
                      levels = c("Bad", "Good"))

# Revisar estructura
str(datos)

table(datos$Class)

set.seed(123)

indices <- createDataPartition(
  datos$Class,
  p = 0.70,
  list = FALSE
)

train <- datos[indices, ]
test  <- datos[-indices, ]

# Control de validación cruzada
control <- trainControl(
  method = "cv",
  number = 5,
  classProbs = TRUE,
  summaryFunction = twoClassSummary,
  savePredictions = "final"
)

# AdaBoost

library(adabag)

set.seed(123)

modelo_ada <- boosting(
  Class ~ .,
  data = train,
  boos = TRUE,
  mfinal = 100,
  control = rpart.control(
    maxdepth = 1,
    cp = 0
  )
)

# Predicciones
pred_ada <- predict(
  modelo_ada,
  newdata = test
)

# Clasificación
clase_ada <- pred_ada$class

# Probabilidades
prob_ada <- pred_ada$prob[, 1]

# Matriz de confusión
confusionMatrix(
  factor(clase_ada, levels = levels(test$Class)),
  test$Class,
  positive = "Bad"
)

# Gradient Boosting

library(gbm)

# Variable binaria
train_gbm <- train
test_gbm  <- test

train_gbm$Bad <- as.integer(
  train_gbm$Class == "Bad"
)

test_gbm$Bad <- as.integer(
  test_gbm$Class == "Bad"
)

# Ajustar Gradient Boosting
set.seed(123)

modelo_gbm <- gbm(
  Bad ~ . - Class,
  data = train_gbm,
  distribution = "bernoulli",
  n.trees = 2000,
  interaction.depth = 2,
  shrinkage = 0.01,
  n.minobsinnode = 10,
  cv.folds = 5,
  bag.fraction = 0.8,
  train.fraction = 1,
  verbose = FALSE
)

# Determinar el número óptimo de árboles
arboles_optimos <- gbm.perf(
  modelo_gbm,
  method = "cv",
  plot.it = TRUE
)

# Predicciones
prob_gbm <- predict(
  modelo_gbm,
  newdata = test_gbm,
  n.trees = arboles_optimos,
  type = "response"
)

# Clasificación con umbral 0.5
clase_gbm <- ifelse(
  prob_gbm >= 0.5,
  "Bad",
  "Good"
)

clase_gbm <- factor(
  clase_gbm,
  levels = levels(test$Class)
)

# Matriz de confusión
confusionMatrix(
  clase_gbm,
  test$Class,
  positive = "Bad"
)


# XGBoost

library(xgboost)

# Matrices de diseño
X_train <- model.matrix(
  Class ~ .,
  data = train
)[, -1]

X_test <- model.matrix(
  Class ~ .,
  data = test
)[, -1]

# Variable respuesta: 1 = Bad, 0 = Good
y_train <- as.integer(train$Class == "Bad")
y_test  <- as.integer(test$Class == "Bad")

# Objetos DMatrix
dtrain <- xgb.DMatrix(
  data = X_train,
  label = y_train
)

dtest <- xgb.DMatrix(
  data = X_test,
  label = y_test
)
# Parámetros del modelo
parametros <- list(
  objective = "binary:logistic",
  eval_metric = "auc",
  eta = 0.05,
  max_depth = 3,
  min_child_weight = 5,
  subsample = 0.8,
  colsample_bytree = 0.8,
  lambda = 1,
  alpha = 0
)

set.seed(123)

cv_xgb <- xgb.cv(
  params = parametros,
  data = dtrain,
  nrounds = 2000,
  nfold = 5,
  stratified = TRUE,
  early_stopping_rounds = 30,
  maximize = TRUE,
  verbose = 1
)

# Número óptimo de iteraciones
mejor_iteracion <- if (!is.null(cv_xgb$best_iteration)) cv_xgb$best_iteration else cv_xgb$niter

mejor_iteracion

set.seed(123)

modelo_xgb <- xgb.train(
  params = parametros,
  data = dtrain,
  nrounds = mejor_iteracion,
  verbose = 0
)

# Probabilidades estimadas
prob_xgb <- predict(
  modelo_xgb,
  newdata = dtest
)

# Clasificación
clase_xgb <- ifelse(
  prob_xgb >= 0.5,
  "Bad",
  "Good"
)

clase_xgb <- factor(
  clase_xgb,
  levels = levels(test$Class)
)

# Matriz de confusión
confusionMatrix(
  clase_xgb,
  test$Class,
  positive = "Bad"
)

importancia <- xgb.importance(
  model = modelo_xgb,
  feature_names = colnames(X_train)
)

print(importancia)

# Gráfica de importancia
xgb.plot.importance(
  importance_matrix = importancia,
  top_n = 15
)
library(pROC)
library(caret)

evaluar_modelo <- function(probabilidades, real,
                           umbral = 0.5) {
  
  predicciones <- factor(
    ifelse(probabilidades >= umbral, "Bad", "Good"),
    levels = c("Bad", "Good")
  )
  
  real <- factor(real, levels = c("Bad", "Good"))
  
  cm <- confusionMatrix(
    predicciones,
    real,
    positive = "Bad"
  )
  
  roc_obj <- roc(
    response = real,
    predictor = probabilidades,
    levels = c("Good", "Bad"),
    direction = "<",
    quiet = TRUE
  )
  
  c(
    Accuracy = unname(cm$overall["Accuracy"]),
    Recall = unname(cm$byClass["Sensitivity"]),
    Specificity = unname(cm$byClass["Specificity"]),
    Precision = unname(cm$byClass["Pos Pred Value"]),
    F1 = unname(cm$byClass["F1"]),
    AUC = as.numeric(auc(roc_obj))
  )
}

resultados <- rbind(
  
  AdaBoost = evaluar_modelo(
    prob_ada, test$Class
  ),
  
  GradientBoosting = evaluar_modelo(
    prob_gbm, test$Class
  ),
  
  XGBoost = evaluar_modelo(
    prob_xgb, test$Class
  )
)

round(resultados, 4)

resultados_df <- data.frame(
  Modelo = rownames(resultados),
  resultados,
  row.names = NULL
)

library(ggplot2)
library(tidyr)

resultados_long <- pivot_longer(
  resultados_df,
  cols = -Modelo,
  names_to = "Medida",
  values_to = "Valor"
)

ggplot(resultados_long,
       aes(x = Modelo, y = Valor,
           fill = Modelo)) +
  
  geom_col(position = "dodge") +
  
  facet_wrap(~ Medida, scales = "free_y") +
  
  theme_minimal() +
  
  labs(
    title = "Comparación de algoritmos Boosting",
    x = "Algoritmo",
    y = "Valor de la medida"
  ) +
  
  theme(legend.position = "none")