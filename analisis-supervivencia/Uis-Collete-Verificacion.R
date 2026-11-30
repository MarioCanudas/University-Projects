library(survival)

uis <- read.csv("uis.csv")
uis$id <- NULL
uis$ivhxnuevo <- NULL
uis$los <- NULL
str(uis)

uis <- na.exclude(uis)

to_factor <- c("hercoc", "ivhx", "race", "treat", "site")
uis[to_factor] <- lapply(uis[to_factor], factor)

str(uis)

fit_full <- coxph(
  Surv(time, censor) ~ .,
  data = uis, ties = "efron", x = TRUE, y = TRUE
)
summary(fit_full)

# Paso 1: Pruebas unicas ...
vars <- setdiff(names(uis), c("time", "censor"))

m_paso1<- lapply(vars, function(v) {
  f <- as.formula(paste("Surv(time, censor) ~", v))
  coxph(f, data = uis)
})
names(m_paso1) <- vars

# ... detemrinar cuales son significativas
summ_uni <- lapply(m_paso1, summary)

p_valores_uni <- do.call(rbind, lapply(names(summ_uni), function(v) {
  coeficientes <- summ_uni[[v]]$coefficients

  data.frame(
    variable = v,
    termino = rownames(coeficientes),
    p_valor = coeficientes[, "Pr(>|z|)"],
    row.names = NULL
  )
}))

p_valores_uni$significativa <- p_valores_uni$p_valor < 0.05
p_valores_uni[order(p_valores_uni$p_valor), ]

signif_por_variable <- tapply(
  p_valores_uni$p_valor < 0.05,
  p_valores_uni$variable,
  any
)

vars_sig <- names(signif_por_variable[signif_por_variable])
vars_no_sig <- names(signif_por_variable[!signif_por_variable])

# Paso 2
formula_paso2 <- reformulate(
  vars_sig,
  response = "Surv(time, censor)"
)

m_paso2 <- coxph(
  formula_paso2,
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso2)

m_paso2 <- coxph(
  update(formula_paso2, . ~ . - becktota),
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso2)

m_paso2 <- coxph(
  update(formula_paso2, . ~ . - becktota - race),
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso2)

formula_paso2_final <- update(formula_paso2, . ~ . - race - becktota)

# Paso 3
m_paso3_age <- coxph(
  update(formula_paso2_final, . ~ . + age),
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso3_age)

m_paso3_age_hercoc <- coxph(
  update(formula_paso2_final, . ~ . + age + hercoc),
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso3_age_hercoc)

m_paso3_age_site <- coxph(
  update(formula_paso2_final, . ~ . + age + site),
  data = uis,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso3_age_site)

modelo_final <- m_paso3_age
formula_final <- update(formula_paso2_final, . ~ . + age)
summary(modelo_final)

zph <- cox.zph(modelo_final, transform = "km")
print(zph)

plot(zph)

dev <- residuals(modelo_final, type = "deviance")
mar <- residuals(modelo_final, type = "martingale")

plot(uis$age,mar,
xlab="Edad(anos)",
ylab="Residualmartingala",
pch=19,col="gray40")
lines(lowess(uis$age,mar,f=2/3),
col="red",lwd=2)
abline(h=0,lty=3)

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
dfb <- residuals(modelo_final, type = "dfbeta")
dfbs <- residuals(modelo_final, type = "dfbetas")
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
apply(abs(dfbs), 2, which.max) 

# Reajuste dejando fuera cada observacion senalada
casos <- unique(unlist(apply(abs(dfbs), 2,
  function(z) order(z,
    decreasing = TRUE)[1:5]))
)

coef_base <- coef(modelo_final)
sensibilidad <- lapply(casos, function(i) {
  coef(coxph(formula_final,
  data = uis[-i, ]))
})
names(sensibilidad) <- casos
sensibilidad

# Extraer la respuesta utilizada realmente en el modelo
y_fit <- modelo_final$y
# Para Surv(time, event), la segunda columna es el indicador
event_fit <- as.integer(y_fit[, 2])
# Obtener los residuales martingala
mart <- as.numeric(
residuals(modelo_final, type = "martingale")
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
