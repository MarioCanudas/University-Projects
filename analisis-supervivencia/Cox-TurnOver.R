library(survival)

# -----------------------------------------------------------------------------
# Lectura y revisión inicial de los datos
# -----------------------------------------------------------------------------
# Se carga la base desde el directorio de trabajo.
data <- read.csv("turnover.csv", encoding = "UTF-8")

cat("Datos faltantes totales:", sum(is.na(data)), "\n")
str(data)

# -----------------------------------------------------------------------------
# Transformación de variables categóricas
# -----------------------------------------------------------------------------
# stag mide el tiempo de seguimiento y event es la indicadora de salida.
# Ambas permanecen numéricas porque el modelo Cox las requiere así.
d0 <- transform(
  data,
  gender = factor(gender,
                  levels = c("m", "f"),
                  labels = c("Hombre", "Mujer")),
  industry = factor(industry),
  profession = factor(profession),
  traffic = factor(traffic),
  coach = factor(coach,
                 levels = c("no", "yes", "my head"),
                 labels = c("Sin coach", "Con coach", "Fue su propio jefe")),
  head_gender = factor(head_gender,
                       levels = c("m", "f"),
                       labels = c("Jefatura masculina", "Jefatura femenina")),
  greywage = factor(greywage,
                    levels = c("white", "grey"),
                    labels = c("Salario formal", "Salario irregular")),
  way = factor(way,
               levels = c("bus", "car", "foot"),
               labels = c("Autobús", "Automóvil", "A pie"))
)

str(d0)

# -----------------------------------------------------------------------------
# Conjunto de análisis completo
# -----------------------------------------------------------------------------
vars <- c(
  "stag", "event", "age", "gender", "industry", "profession",
  "traffic", "coach", "head_gender", "greywage", "way",
  "extraversion", "independ", "selfcontrol", "anxiety", "novator"
)

# No se encontraron datos faltantes, por lo que ninguna observación se eliminará.
# complete.cases se conserva para que el procedimiento siga funcionando si
# posteriormente se agregan valores faltantes a la base.
d <- d0[complete.cases(d0[, vars]), vars]

# Se establecen referencias fáciles de interpretar.
d$gender <- relevel(d$gender, ref = "Hombre")
d$greywage <- relevel(d$greywage, ref = "Salario formal")
d$way <- relevel(d$way, ref = "Autobús")

cat("Observaciones utilizadas:", nrow(d), "\n")
table(d$event)

summary(d[, c("stag", "age", "extraversion", "independ",
              "selfcontrol", "anxiety", "novator")])

table(d$gender, d$event)
table(d$greywage, d$event)
table(d$way, d$event)

# -----------------------------------------------------------------------------
# Modelo completo y selección backward
# -----------------------------------------------------------------------------
# Esta sección conserva el procedimiento anterior: se ajusta primero el modelo
# con todas las covariables disponibles y luego se elimina paso a paso la que
# produce una mayor mejora del AIC.
fit_full <- coxph(
  Surv(stag, event) ~ age + gender + industry + profession + traffic +
    coach + head_gender + greywage + way + extraversion + independ +
    selfcontrol + anxiety + novator,
  data = d,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(fit_full)

# El criterio k = 2 corresponde al AIC. backward conserva el modelo con menor
# AIC entre los candidatos obtenidos al eliminar una variable a la vez.
fit_back <- step(
  fit_full,
  direction = "backward",
  trace = 0,
  k = 2
)

formula(fit_back)
AIC(fit_full, fit_back)
summary(fit_back)

# -----------------------------------------------------------------------------
# PASO 1: ajustes univariados
# -----------------------------------------------------------------------------
# Se ajusta un modelo Cox separado para cada posible covariable.
# Para factores con varias categorías, se usa el p-valor Wald global del modelo
# univariado, no el p-valor de una sola categoría dummy.
candidatas <- c(
  "age", "gender", "industry", "profession", "traffic", "coach",
  "head_gender", "greywage", "way", "extraversion", "independ",
  "selfcontrol", "anxiety", "novator"
)

ajustes_uni <- lapply(candidatas, function(v) {
  formula_uni <- as.formula(paste("Surv(stag, event) ~", v))
  coxph(
    formula_uni,
    data = d,
    ties = "efron",
    na.action = na.omit
  )
})
names(ajustes_uni) <- candidatas

# Resumen univariado y tabla de decisión.
lapply(ajustes_uni, summary)

p_univariados <- sapply(ajustes_uni, function(modelo) {
  unname(as.numeric(summary(modelo)$waldtest["pvalue"]))
})
names(p_univariados) <- candidatas

tabla_paso1 <- data.frame(
  Variable = names(p_univariados),
  P_Valor = p_univariados,
  Significativa = p_univariados < 0.05,
  row.names = NULL
)

tabla_paso1

# La regla del algoritmo es seleccionar las variables con p < 0.05.
# Por resultados univariados, se excluyen inicialmente gender, coach,
# head_gender, independ y novator; además, anxiety queda fuera por p = 0.056.
significativas_paso1 <- names(p_univariados)[p_univariados < 0.05]
significativas_paso1

# -----------------------------------------------------------------------------
# PASO 2: modelo con todas las variables significativas en el paso 1
# -----------------------------------------------------------------------------
formula_paso2 <- as.formula(paste(
  "Surv(stag, event) ~",
  paste(significativas_paso1, collapse = " + ")
))

m_completo <- coxph(
  formula_paso2,
  data = d,
  ties = "efron",
  x = TRUE,
  y = TRUE
)
summary(m_completo)

# Se revisa si alguna variable del modelo pierde significancia al ajustarse
# conjuntamente. Para factores de varias categorías se usa la prueba LRT global.
prueba_multivariable <- drop1(m_completo, test = "Chisq")
prueba_multivariable

# Para mantener una decisión coherente con la regla p < 0.05, se elimina
# solamente una variable si su prueba global tiene p >= 0.05. En esta base,
# drop1 no identifica una variable candidata global a retiro.
variables_retirar <- rownames(prueba_multivariable)[
  rownames(prueba_multivariable) %in% significativas_paso1 &
    prueba_multivariable$`Pr(>Chi)` >= 0.05
]
variables_retirar

m_paso2 <- m_completo

while (length(variables_retirar) > 0) {
  variable_retirar <- variables_retirar[1]
  
  significativas_paso1 <- setdiff(significativas_paso1, variable_retirar)
  formula_paso2 <- as.formula(paste(
    "Surv(stag, event) ~",
    paste(significativas_paso1, collapse = " + ")
  ))
  m_paso2 <- coxph(formula_paso2, data = d, ties = "efron")
  
  prueba_multivariable <- drop1(m_paso2, test = "Chisq")
  variables_retirar <- rownames(prueba_multivariable)[
    rownames(prueba_multivariable) %in% significativas_paso1 &
      !is.na(prueba_multivariable$`Pr(>Chi)`) &
      prueba_multivariable$`Pr(>Chi)` >= 0.05
  ]
}

formula(m_paso2)
summary(m_paso2)

# -----------------------------------------------------------------------------
# PASO 3: probar nuevamente las variables omitidas inicialmente
# -----------------------------------------------------------------------------
# Se agregan una por una las variables que no fueron significativas en el paso 1.
# Se conservan únicamente las que mejoran el modelo según LRT y AIC.
omitidas_paso1 <- setdiff(candidatas, significativas_paso1)
omitidas_paso1

modelo_candidato <- m_paso2
mejores_variables <- character(0)

for (variable in omitidas_paso1) {
  lado_derecho_actual <- paste(
    attr(terms(formula(modelo_candidato)), "term.labels"),
    collapse = " + "
  )
  formula_candidata <- as.formula(paste(
    "Surv(stag, event) ~",
    lado_derecho_actual,
    "+", variable
  ))
  modelo_temporal <- coxph(
    formula_candidata,
    data = d,
    ties = "efron",
    x = TRUE,
    y = TRUE
  )
  
  ll_base <- as.numeric(logLik(modelo_candidato))
  ll_temporal <- as.numeric(logLik(modelo_temporal))
  df_lrt <- attr(logLik(modelo_temporal), "df") - attr(logLik(modelo_candidato), "df")
  estadistico_lrt <- 2 * (ll_temporal - ll_base)
  p_lrt <- pchisq(estadistico_lrt, df = df_lrt, lower.tail = FALSE)
  
  mejora_aic <- AIC(modelo_temporal) < AIC(modelo_candidato)
  
  cat(
    "Variable omitida:", variable,
    "| LRT p =", format(p_lrt, digits = 4),
    "| AIC mejora =", mejora_aic, "\n"
  )
  
  if (!is.na(p_lrt) && p_lrt < 0.05 && mejora_aic) {
    modelo_candidato <- modelo_temporal
    mejores_variables <- c(mejores_variables, variable)
  }
}

# anxiety fue omitida por p = 0.056 en el paso 1, pero al incorporar las demás
# covariables mejora el ajuste: debe agregarse al modelo candidato. Las demás
# variables omitidas no cumplen simultáneamente LRT p < 0.05 y menor AIC.
mejores_variables
modelo_final <- modelo_candidato
formula(modelo_final)
summary(modelo_final)
AIC(m_paso2, modelo_final)

# -----------------------------------------------------------------------------
# Diagnóstico final del modelo seleccionado
# -----------------------------------------------------------------------------
# Se verifica el supuesto de riesgos proporcionales con el modelo final.
zph <- cox.zph(modelo_final, transform = "km")
zph

# Los residuos ayudan a revisar observaciones extremas y posible falta de ajuste.
dev <- residuals(modelo_final, type = "deviance")
mar <- residuals(modelo_final, type = "martingale")

par(mfrow = c(1, 2))
plot(dev,
     ylab = "Residual de deviance",
     xlab = "Índice",
     pch = 19)
abline(h = c(-2, 2), lty = 2, col = "red")

plot(mar,
     ylab = "Residual de martingala",
     xlab = "Índice",
     pch = 19)
abline(h = 0, lty = 3)
par(mfrow = c(1, 1))

# Observaciones con deviance absoluta mayor que 2.
which(abs(dev) > 2)

