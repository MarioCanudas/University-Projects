# Máquinas de soporte vectorial
library(e1071)
library(ggplot2)

# 1. Generar datos linealmente separables en R^2
set.seed(42)

x1 <- matrix(rnorm(40, mean = 0, sd = 0.8), ncol = 2)
x2 <- matrix(rnorm(40, mean = 3, sd = 1.2), ncol = 2)
X <- rbind(x1, x2)
y <- factor(c(rep(-1, 20), rep(1, 20)))
datos <- data.frame(X1 = X[, 1], X2 = X[, 2], Clase = y)

# 2. Ajustar SVM lineal (coste elevado para simular margen duro)
modelo_svm <- svm(
  Clase ~ X1 + X2,
  data = datos,
  kernel = "linear",
  cost = 100,
  scale = FALSE
)

# 3. Inspeccionar vectores de soporte
modelo_svm
cat("Índices de vectores de soporte:", modelo_svm$index, "\n")

# Extraer el vector normal beta y el sesgo beta0
beta <- t(modelo_svm$coefs) %*% modelo_svm$SV
beta0 <- -modelo_svm$rho

# Calcular pendiente e intercepto para graficar en R^2:
# beta0 + beta1 * X1 + beta2 * X2 = 0
pendiente <- -beta[1] / beta[2]
intercepto <- -beta0 / beta[2]
margen <- 1 / beta[2]

ggplot(datos, aes(x = X1, y = X2, color = Clase)) +
  geom_point(size = 3) +
  # Resaltar vectores de soporte
  geom_point(
    data = datos[modelo_svm$index, ],
    aes(x = X1, y = X2),
    color = "black",
    shape = 1,
    size = 5,
    stroke = 1.2
  ) +
  geom_abline(
    intercept = intercepto,
    slope = pendiente,
    color = "black",
    linewidth = 1
  ) +
  geom_abline(
    intercept = intercepto + margen,
    slope = pendiente,
    linetype = "dashed"
  ) +
  geom_abline(
    intercept = intercepto - margen,
    slope = pendiente,
    linetype = "dashed"
  ) +
  theme_minimal() +
  labs(title = "Clasificador de margen máximo y vectores de soporte")

