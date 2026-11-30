library(survival)

data("lung", package = "survival")
sum(is.na(lung))
na.omit(lung)
str(lung)
?lung

d0 <- transform(lung,
                event = as.integer(status == 2),
                sex = factor(sex, levels = c(1, 2),
                             labels = c("Hombre", "Mujer")),
                ph.ecog = factor(ph.ecog)
              )

vars <- c("time", "event", "age", "sex",
          "ph.ecog", "meal.cal", "wt.loss")

d <- d0[complete.cases(d0[, vars]), vars]
d$sex <- relevel(d$sex, ref = "Hombre")
d$ph.ecog <- relevel(d$ph.ecog, ref = "0")

nrow(d)

table(d$event)

summary(d[, c("time", "age", "meal.cal", "wt.loss")])

table(d$sex, d$event)

table(d$ph.ecog, d$event)

fit_full <- coxph(
  Surv(time, event) ~ age + sex + ph.ecog +
    meal.cal + wt.loss,
  data = d, ties = "efron", x = TRUE
)
summary(fit_full)

# Modelo completo -> eliminar terminos si mejora el AIC
fit_back <- step(fit_full, direction = "backward",
                 trace = 0, k = 2)
formula(fit_back)
AIC(fit_full, fit_back)
summary(fit_back)

fit <- coxph(
  Surv(time, event) ~ age + sex + ph.ecog,
  data = d, x = TRUE, y = TRUE
)
summary(fit)

zph <- cox.zph(fit, transform = "km")
print(zph)

par(mfrow = c(2,2))
plot(zph)
par(mfrow = c(1,1))

dev <- residuals(fit, type = "deviance")
mar <- residuals(fit, type = "martingale")

par(mfrow = c(1,2))
plot(dev, ylab = "Residual deviance",
     xlab = "Indice", pch = 19)
abline(h = c(-2,2), lty = 2, col = "red")
plot(mar, ylab = "Residual martingala",
     xlab = "Indice", pch = 19)
abline(h = 0, lty = 3)
par(mfrow = c(1,1))
which(abs(dev) > 2)

par(mfrow = c(1,2))
dfb <- residuals(fit, type = "dfbeta")
dfbs <- residuals(fit, type = "dfbetas")
# Graficas por coeficiente
matplot(dfb, type = "h", lty = 1,
xlab = "Observacion",
ylab = "DFBETA")
abline(h = 0, lty = 2)
matplot(dfbs, type = "h", lty = 1,
xlab = "Observacion",
ylab = "DFBETAS")
abline(h = c(-2,2), lty = 2, col = "red")
par(mfrow = c(1,1))

# Casos con mayor cambio absoluto por coeficiente
apply(abs(dfbs), 2, which.max) # 25 aparece dos veces por que en almenos 2 betas
# esta causando inestabilidad

# Reajuste dejando fuera cada observacion senalada
casos <- unique(unlist(apply(abs(dfbs), 2,
  function(z) order(z,
    decreasing = TRUE)[1:5]))
)

coef_base <- coef(fit)
sensibilidad <- lapply(casos, function(i) {
  coef(coxph(Surv(time, event) ~ age + sex + ph.ecog,
  data = d[-i, ]))
})
names(sensibilidad) <- casos
sensibilidad

# Extraer la respuesta utilizada realmente en el modelo
y_fit <- fit$y
# Para Surv(time, event), la segunda columna es el indicador
event_fit <- as.integer(y_fit[, 2])
# Obtener los residuales martingala
mart <- as.numeric(
residuals(fit, type = "martingale")
)
# Verificar las longitudes
cat("Nmero de eventos/censuras:", length(event_fit), "\n")
cat("Nmero de residuales:", length(mart), "\n")
stopifnot(length(event_fit) == length(mart))

# Calcular los residuales de Cox-Snell
cox_snell <- event_fit - mart
# Verificar que sean no negativos
stopifnot(all(cox_snell >= -1e-8))
# Corregir posibles errores numricos muy pequeos
cox_snell <- pmax(cox_snell, 0)
# Estimar la supervivencia de los residuales
cs <- survfit(
Surv(cox_snell, event_fit) ~ 1
)

# Graficar el riesgo acumulado
plot( cs, fun = "cumhaz",
xlab = "Residual de Cox-Snell",
ylab = "Riesgo acumulado estimado",
main = "Validacin del modelo mediante Cox-Snell",
col = "blue",
lwd = 2
)
# Lnea de referencia
abline(a = 0, b = 1, col = "red", lty = 2,
lwd = 2
)
legend(
"topleft", legend = c("Riesgo acumulado estimado",
"Lnea de referencia"),
col = c("blue", "red"), lty = c(1, 2),
lwd = 2
)