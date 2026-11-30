library(survival)

data("lung", package = "survival")

lung <- na.omit(lung)
lung$inst <- NULL

str(lung)

# status: 2 = muerte; 1 = censura en esta base
lung$evento <- as.integer(lung$status == 2)
lung$sex <- factor(lung$sex,
                    levels = c(1, 2),
                    labels = c("hombre", "mujer"))
lung$ph.ecog <- as.factor(lung$ph.ecog)

vars <- c("age", "sex", "ph.ecog", "wt.loss", "meal.cal")

# Paso 1: Pruebas unicas ...
ajustes_uni <- lapply(vars, function(v) {
  f <- as.formula(paste("Surv(time, evento) ~", v))
  coxph(f, data = lung)
})
names(ajustes_uni) <- vars

# ... detemrinar cuales son significativas
lapply(ajustes_uni, summary)

# Paso 2: Ajustar un modelo con todas las variables significantes
m_completo <- coxph(
  Surv(time, evento) ~ age + sex + ph.ecog,
  data = lung, na.action = na.omit
)
summary(m_completo)

# Nuestra regla de seleccion es escoger las variables con p-value < 0.05
# en este caso age tiene p-value = 0.24637 > 0.05, entonces la quitamos
m_paso2 <- update(m_completo, ~ . - age)
summary(m_paso2)

# Paso 3: Agregar las variables que omitimos en el paso 1 por no
# ser significativas
m_paso3 <- m_completo <- coxph(
  Surv(time, evento) ~ sex + ph.ecog + wt.loss,
  data = lung, na.action = na.omit
)
summary(m_paso3) # no significativa

m_paso3 <- m_completo <- coxph(
  Surv(time, evento) ~ sex + ph.ecog + meal.cal,
  data = lung, na.action = na.omit
)
summary(m_paso3) #no sifnificatica

# no agregamos ninguna al modelo final pues ninguna mejoro el modelo

modelo_final <- m_paso2
summary(modelo_final)

d0 <-transform(lung,
  event= as.integer(status ==2),
  sex= factor(sex, levels = c(1,2),
  labels = c("Hombre","Mujer")),
  ph.ecog= factor(ph.ecog)
)
d0 <- na.omit(d0)

fit <-coxph(Surv(time,event)~ age+sex+ph.ecog, data=d0, x=TRUE, y=TRUE)

zph <- cox.zph(modelo_final, transform ="km")
print(zph)
