library(survival)
library(glue)
library(KMsurv)
library(MASS)
library(flexsurv)
library(graphics)
library(survminer)

# ========================================================
# 1. Análisis exploratorio
# ========================================================
data <- read.csv("datos.csv")
data$X <- NULL
 
sum(is.na(data)) # hay NAs?

summary(data) 
# se 

to_factor <- c("Fumar", "Producto", "Sexo")
data[to_factor] <- lapply(data[to_factor], factor)

str(data)

n <- nrow(data)
n

# ¿cuantas censuras tenemos
n_censuras <- sum(data$censura == 0)
porc_censuras <- round(n_censuras / n, 4)
glue("Número de censuras: {n_censuras}")
glue("Porcentaje de censuras: {porc_censuras * 100}%")

# Paleta y parámetros gráficos del reporte
azul <- "#0B2A5B"
oro <- "#C29B2E"
azul_claro <- "#EEF0F4"
oro_claro <- "#F6F1E2"
oro_oscuro <- "#7E651E"

par(
  bg = "white",
  fg = azul,
  col.axis = azul,
  col.lab = azul,
  col.main = azul,
  mar = c(4.5, 4.5, 3, 1),
  las = 1
)

hist(
  data$Edad,
  breaks = "FD",
  col = azul_claro,
  border = azul,
  main = "Distribución de la edad",
  xlab = "Edad (años)",
  ylab = "Frecuencia"
)
hist(
  data$Tiempo,
  breaks = "FD",
  col = oro_claro,
  border = oro_oscuro,
  main = "Distribución del tiempo de seguimiento",
  xlab = "Tiempo",
  ylab = "Frecuencia"
)

boxplot(Tiempo ~ Fumar,
        data = data,
        main = "Tiempo de seguimiento por condición de fumador",
        xlab = "Fumar",
        ylab = "Tiempo",
        col = rep(c(azul_claro, oro_claro), length.out = nlevels(data$Fumar)),
        border = c(azul, oro_oscuro),
        medcol = oro_oscuro,
        whiskcol = azul,
        staplecol = azul,
        outcol = azul,
        pch = 21,
        bg = oro_claro)

# Kaplan Meier del modelo complero
data.surv <- Surv(data$Tiempo, data$censura)
summary(data.surv)
str(data.surv)

data.km <- survfit(data.surv ~ 1, type = "kaplan-meier", data = data, conf.type = "plain")
plot(
  data.km,
  conf.int = TRUE,
  xlab = "Tiempo de seguimiento",
  ylab = "Probabilidad de supervivencia",
  main = "Curva de supervivencia de Kaplan-Meier",
  col = azul,
  lwd = 2.5,
  lty = 1,
  mark.time = TRUE
)

summary(data.km)

#estimacion de kaplan meier por la variable categorica producto
data.km.producto <- survfit(
  Surv(Tiempo, censura) ~ Producto,
  data = data,
  conf.type = "plain"
)

n_productos <- length(data.km.producto$strata)
colores <- rep(c(azul, oro_oscuro), length.out = n_productos)
tipos_linea <- rep(c(1, 2), length.out = n_productos)

plot(
  data.km.producto,
  col = colores,
  lwd = 2.2,
  lty = tipos_linea,
  conf.int = FALSE,
  xlab = "Tiempo de seguimiento",
  ylab = "Probabilidad de supervivencia",
  main = "Curvas de supervivencia según producto",
  ylim = c(0, 1),
  las = 1,
  cex.lab = 1,
  cex.main = 1.1,
  font.main = 2,
  bty = "l",
  mark.time = TRUE
)

legend(
  "bottomleft",
  legend = names(data.km.producto$strata),
  col = colores,
  lwd = 2.2,
  lty = tipos_linea,
  title = "Tipo de producto",
  cex = 0.85,
  bty = "n"
)

#Prueba de hipotesis log rank para producto
survdiff(
  Surv(Tiempo, censura) ~ Producto,
  data = data,
  rho = 0
)


#Comparaciones multiples para producto
pairwise_survdiff(
    Surv(Tiempo, censura) ~ Producto,
    data = data,
    p.adjust.method = "bonferroni"
)


# ========================================================
# 2. Algoritmo de Collete para el modelo
# ========================================================

# Revisar el modelo completo
formula_completa <- as.formula("Surv(Tiempo, censura) ~ .")
modelo_completo <- coxph(
  formula_completa,
  data = data,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(modelo_completo)

# Paso 1: Pruebas unitarias
vars <- setdiff(names(data), c("Tiempo", "censura"))
vars

m_paso1<- lapply(vars, function(v) {
  f <- as.formula(paste("Surv(Tiempo, censura) ~", v))
  coxph(f, data = data)
})
names(m_paso1) <- vars

# Detemrinar cuales son significativas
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

# Variables significativas de manera individual
vars_sig <- names(signif_por_variable[signif_por_variable])
vars_sig

# Variables no significativas de manera individual
vars_no_sig <- names(signif_por_variable[!signif_por_variable])
vars_no_sig

# Paso 2: Modelo con las variables significativas
formula_paso2 <- reformulate(
  vars_sig,
  response = "Surv(Tiempo, censura)"
)
m_paso2 <- coxph(
  formula_paso2,
  data = data,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso2)
# Ambas resultaron significativas en precensia de la otra

formula_paso2_final <- formula_paso2

# Paso 3: Probar las variables descartadas en el paso 1
m_paso3_Fumar <- coxph(
  update(formula_paso2_final, . ~ . + Fumar),
  data = data,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso3_Fumar)
# No es significativa en presencia de las demas

m_paso3_Sexo <- coxph(
  update(formula_paso2_final, . ~ . + Sexo),
  data = data,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_paso3_Sexo)
# No es significativa en presencia de las demas

formula_final <- formula_paso2
formula_final

modelo_final <- coxph(
  formula_final,
  data = data,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(modelo_final)

# prueba de hipotesis para riesgos proporcionales 
zph <- cox.zph(modelo_final, transform = "km")
print(zph)

#GraficasdeSchoenfeld escalados
par(mfrow = c(1, 2))
plot(zph, col = azul, lwd = 2, pch = 16, cex = 0.65)
par(mfrow = c(1, 1))


dev <- residuals(modelo_final, type = "deviance")
mar <- residuals(modelo_final, type = "martingale")

par(mfrow = c(1,2))
plot(dev, ylab = "Residual deviance",
  xlab = "Índice", pch = 21, bg = azul_claro, col = azul,
  main = "Residuales de devianza")
abline(h = c(-2, 2), lty = 2, col = oro_oscuro, lwd = 1.5)
plot(mar, ylab = "Residual martingala",
  xlab = "Índice", pch = 21, bg = oro_claro, col = oro_oscuro,
  main = "Residuales de martingala")
abline(h = 0, lty = 3, col = azul, lwd = 1.5)
par(mfrow = c(1,1))
which(abs(dev) > 2)

# Diagnóstico de influencia por observación
dfb <- residuals(modelo_final, type = "dfbeta")
dfbs <- residuals(modelo_final, type = "dfbetas")
colores_influencia <- rep(c(azul, oro_oscuro), length.out = ncol(dfb))

par(mfrow = c(1, 2))
matplot(
  dfb,
  type = "h",
  lty = 1,
  lwd = 1.2,
  col = colores_influencia,
  xlab = "Observación",
  ylab = "DFBETA",
  main = "Influencia en escala original"
)
abline(h = 0, lty = 2, col = azul, lwd = 1.2)

matplot(
  dfbs,
  type = "h",
  lty = 1,
  lwd = 1.2,
  col = colores_influencia,
  xlab = "Observación",
  ylab = "DFBETAS",
  main = "Influencia estandarizada"
)
abline(h = c(-2, 2), lty = 2, col = oro_oscuro, lwd = 1.2)
par(mfrow = c(1, 1))

# Modeloauxiliarsinedad; conservalasdemascovariables

mart_edad<-residuals(modelo_completo,type="martingale")

plot(data$Edad,mart_edad,
xlab = "Edad (años)",
ylab = "Residual de martingala",
main = "Residuos martingala frente a edad",
pch = 21,
bg = azul_claro,
col = azul)

lines(lowess(data$Edad,mart_edad,f=2/3),
col = oro_oscuro,
lwd = 2.5)

abline(h = 0, lty = 3, col = azul, lwd = 1.2)
