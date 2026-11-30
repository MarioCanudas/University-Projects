# Laboratorio: modelos lineales y metodos de regularizacion
#
# Objetivo: estimar Salary a partir de Hitters y comparar seleccion de
# variables, Ridge, Lasso, PCR y PLS.

# -----------------------------------------------------------------------------
# 1. Preparacion de los datos
# -----------------------------------------------------------------------------

# Cargamos los paquetes usados en las distintas etapas del laboratorio.
library(ISLR2)
library(leaps)
library(glmnet)
library(pls)

# Revisamos la estructura de la base y eliminamos observaciones incompletas.
names(Hitters)
dim(Hitters)
sum(is.na(Hitters$Salary))
Hitters <- na.omit(Hitters)

# model.matrix convierte variables categoricas en variables indicadoras.
# La primera columna es el intercepto, por eso se excluye de los predictores.
x <- model.matrix(Salary ~ ., data = Hitters)[, -1]
y <- Hitters$Salary

# -----------------------------------------------------------------------------
# 2. Seleccion de variables por subconjuntos
# -----------------------------------------------------------------------------

# Probamos todas las combinaciones posibles con 1 hasta 19 predictores.
regfit.full <- regsubsets(Salary ~ ., data = Hitters, nvmax = 19)
reg.summary <- summary(regfit.full)

# Consultamos metricas que equilibran ajuste y complejidad del modelo.
reg.summary$rsq
reg.summary$adjr2
reg.summary$cp
reg.summary$bic

# Seleccionamos el tamano optimo segun R2 ajustado, Cp y BIC.
best_adjr2 <- which.max(reg.summary$adjr2)
best_cp <- which.min(reg.summary$cp)
best_bic <- which.min(reg.summary$bic)
best_adjr2
best_cp
best_bic

# Graficamos las metricas y marcamos sus respectivos puntos optimos.
par(mfrow = c(2, 2))
plot(reg.summary$rss, xlab = "Numero de variables", ylab = "RSS", type = "l")
plot(reg.summary$adjr2, xlab = "Numero de variables",
     ylab = "R2 ajustado", type = "l")
points(best_adjr2, reg.summary$adjr2[best_adjr2], col = "red", cex = 2,
       pch = 20)
plot(reg.summary$cp, xlab = "Numero de variables", ylab = "Cp", type = "l")
points(best_cp, reg.summary$cp[best_cp], col = "red", cex = 2, pch = 20)
plot(reg.summary$bic, xlab = "Numero de variables", ylab = "BIC", type = "l")
points(best_bic, reg.summary$bic[best_bic], col = "red", cex = 2, pch = 20)
par(mfrow = c(1, 1))

# Mostramos los coeficientes de los modelos elegidos por cada criterio.
coef(regfit.full, best_adjr2)
coef(regfit.full, best_cp)
coef(regfit.full, best_bic)

# Forward agrega variables progresivamente y backward las elimina. Son
# aproximaciones mas rapidas que probar todas las combinaciones.
regfit.fwd <- regsubsets(Salary ~ ., data = Hitters, nvmax = 19,
                         method = "forward")
regfit.bwd <- regsubsets(Salary ~ ., data = Hitters, nvmax = 19,
                         method = "backward")
summary.fwd <- summary(regfit.fwd)
summary.bwd <- summary(regfit.bwd)
which.max(summary.fwd$adjr2)
which.max(summary.bwd$adjr2)
coef(regfit.fwd, which.max(summary.fwd$adjr2))
coef(regfit.bwd, which.max(summary.bwd$adjr2))

# -----------------------------------------------------------------------------
# 3. Validacion de la seleccion de variables
# -----------------------------------------------------------------------------

# Separamos los datos en entrenamiento y prueba para medir generalizacion.
set.seed(1)
train_idx <- sample(seq_len(nrow(Hitters)), nrow(Hitters) / 2)
test_idx <- setdiff(seq_len(nrow(Hitters)), train_idx)

# Ajustamos modelos de todos los tamanos usando solo entrenamiento.
regfit.train <- regsubsets(Salary ~ ., data = Hitters[train_idx, ],
                           nvmax = 19)
test_mat <- model.matrix(Salary ~ ., data = Hitters[test_idx, ])
test_errors <- rep(NA_real_, 19)

# Calculamos el MSE de prueba para cada numero de variables.
for (model_size in seq_len(19)) {
  model_coef <- coef(regfit.train, id = model_size)
  predictions <- test_mat[, names(model_coef), drop = FALSE] %*% model_coef
  test_errors[model_size] <- mean(
    (Hitters$Salary[test_idx] - predictions)^2
  )
}
best_test_size <- which.min(test_errors)
test_errors
best_test_size
coef(regfit.train, best_test_size)

# Funcion auxiliar para predecir con un modelo regsubsets seleccionado.
predict.regsubsets <- function(object, newdata, id, ...) {
  model_formula <- as.formula(object$call[[2]])
  model_matrix <- model.matrix(model_formula, newdata)
  model_coef <- coef(object, id = id)
  model_matrix[, names(model_coef), drop = FALSE] %*% model_coef
}

# La validacion cruzada de 10 pliegues repite el entrenamiento y la prueba
# para estimar el MSE promedio de cada tamano de modelo.
set.seed(33)
fold_count <- 10
folds <- sample(rep(seq_len(fold_count), length.out = nrow(Hitters)))
cv_errors <- matrix(NA_real_, fold_count, 19)

for (fold in seq_len(fold_count)) {
  best_fit <- regsubsets(Salary ~ ., data = Hitters[folds != fold, ],
                         nvmax = 19)
  for (model_size in seq_len(19)) {
    predictions <- predict(best_fit, Hitters[folds == fold, ], id = model_size)
    cv_errors[fold, model_size] <- mean(
      (Hitters$Salary[folds == fold] - predictions)^2
    )
  }
}

# Elegimos el tamano con menor MSE promedio y lo ajustamos con todos los datos.
mean_cv_errors <- colMeans(cv_errors)
best_cv_size <- which.min(mean_cv_errors)
plot(mean_cv_errors, type = "b", xlab = "Numero de variables",
     ylab = "MSE promedio de validacion cruzada")
best_cv_size
regfit.cv <- regsubsets(Salary ~ ., data = Hitters, nvmax = 19)
coef(regfit.cv, best_cv_size)

# -----------------------------------------------------------------------------
# 4. Ridge Regression
# -----------------------------------------------------------------------------

# glmnet ajusta una secuencia de modelos. alpha = 0 aplica Ridge, que reduce
# los coeficientes sin llevarlos necesariamente a cero.
lambda_grid <- 10^seq(10, -2, length.out = 100)
ridge.train <- glmnet(x[train_idx, ], y[train_idx], alpha = 0,
                      lambda = lambda_grid,
                      control = list(thresh = 1e-12))

# Medimos un valor concreto de lambda en el conjunto de prueba.
ridge_pred <- predict(ridge.train, s = 4, newx = x[test_idx, ])
ridge_test_mse <- mean((ridge_pred - y[test_idx])^2)
ridge_test_mse

# La validacion cruzada selecciona lambda.min, el valor con menor MSE medio.
set.seed(1)
ridge_cv <- cv.glmnet(x[train_idx, ], y[train_idx], alpha = 0)
plot(ridge_cv)
ridge_lambda <- ridge_cv$lambda.min
ridge_lambda

# Ya elegido lambda, calculamos el MSE final y ajustamos Ridge con todos los
# datos para obtener los coeficientes que se usarian en el modelo final.
ridge_pred <- predict(ridge.train, s = ridge_lambda, newx = x[test_idx, ])
ridge_test_mse <- mean((ridge_pred - y[test_idx])^2)
ridge_test_mse
ridge_final <- glmnet(x, y, alpha = 0)
ridge_coef <- predict(ridge_final, type = "coefficients", s = ridge_lambda)
ridge_coef

# -----------------------------------------------------------------------------
# 5. Lasso
# -----------------------------------------------------------------------------

# alpha = 1 aplica Lasso. Puede hacer que algunos coeficientes sean cero,
# realizando seleccion automatica de variables.
lasso.train <- glmnet(x[train_idx, ], y[train_idx], alpha = 1,
                      lambda = lambda_grid)
plot(lasso.train)

# Seleccionamos lambda.min mediante validacion cruzada.
set.seed(1)
lasso_cv <- cv.glmnet(x[train_idx, ], y[train_idx], alpha = 1)
plot(lasso_cv)
lasso_lambda <- lasso_cv$lambda.min
lasso_lambda

lasso_pred <- predict(lasso.train, s = lasso_lambda, newx = x[test_idx, ])
lasso_test_mse <- mean((lasso_pred - y[test_idx])^2)
lasso_test_mse

# Ajustamos el modelo final con todos los datos y revisamos los coeficientes.
lasso_final <- glmnet(x, y, alpha = 1, lambda = lambda_grid)
lasso_coef <- predict(lasso_final, type = "coefficients", s = lasso_lambda)
lasso_coef
lasso_coef[lasso_coef != 0]

# -----------------------------------------------------------------------------
# 6. Principal Components Regression (PCR)
# -----------------------------------------------------------------------------

# PCR reemplaza los predictores por componentes principales y usa los primeros
# n componentes. scale = TRUE estandariza las variables antes de transformarlas.
set.seed(1)
pcr_fit <- pcr(Salary ~ ., data = Hitters, subset = train_idx,
               scale = TRUE, validation = "CV")
summary(pcr_fit)
validationplot(pcr_fit, val.type = "MSEP")

# Evaluamos cinco componentes en el conjunto de prueba.
pcr_pred <- predict(pcr_fit, newdata = Hitters[test_idx, ], ncomp = 5)
pcr_test_mse <- mean((pcr_pred - y[test_idx])^2)
pcr_test_mse

# -----------------------------------------------------------------------------
# 7. Partial Least Squares (PLS)
# -----------------------------------------------------------------------------

# PLS tambien crea componentes, pero los construye usando la relacion con
# Salary para priorizar componentes que sean utiles para predecir la respuesta.
set.seed(1)
pls_fit <- plsr(Salary ~ ., data = Hitters, subset = train_idx,
                scale = TRUE, validation = "CV")
summary(pls_fit)
validationplot(pls_fit, val.type = "MSEP")

# Evaluamos un componente PLS en el conjunto de prueba.
pls_pred <- predict(pls_fit, newdata = Hitters[test_idx, ], ncomp = 1)
pls_test_mse <- mean((pls_pred - y[test_idx])^2)
pls_test_mse

# -----------------------------------------------------------------------------
# 8. Comparacion final
# -----------------------------------------------------------------------------

# Comparamos todos los metodos usando la misma particion de prueba.
test_mse <- c(
  Ridge = ridge_test_mse,
  Lasso = lasso_test_mse,
  PCR = pcr_test_mse,
  PLS = pls_test_mse
)
test_mse
