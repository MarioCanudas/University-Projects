library(MASS)
library(graphics)
library(lattice)
library(foreign)
library(survival)
library(splines)
library(KMsurv)
require(grDevices)
library(stats)
library(mvtnorm)
library(modeltools)
library(stats4)
library(dplyr)
library(ggfortify)
library(mnormt)
library(survminer)
library(ggplot2)
library(flexsurv)

uis <- read.csv("uis.csv")
uis <- na.exclude(uis)

to_factor <- c("hercoc", "ivhx", "race", "treat", "site")
uis[to_factor] <- lapply(uis[to_factor], factor)

uis.surv <- Surv(uis$time, uis$censor)

# Curvas de supervivencia generales
uis.km <- survfit(uis.surv~1, type="kaplan-meier",data=uis, conf.type="plain")
uis.km.ll <- survfit(uis.surv~1, type="kaplan-meier",data=uis, conf.type="log-log")

# Curvas por subpoblación de ivhx
uis.km.ll.ivhx <- survfit(uis.surv~ivhx, type="kaplan-meier",data=uis, conf.type="log-log")
plot(uis.km.ll.ivhx, conf.int=F, xlab="Tiempo en dias", ylab="Supervivencia",  col=1:3,lab=c(10,10,7), cex=2, lty=1:3)
legend("topright", legend=c("Nunca", "Hace tiempo", "Reciente"), lty=1:3, col=1:3)

# Curvas con dos grupos de ivhx
uis$ivhx_2 <- ifelse(uis$ivhx %in% c(1, 2), "Nunca / Hace tiempo", "Reciente")
uis$ivhx_2 <- factor(uis$ivhx_2)

uis.km.ll.ivhx2 <- survfit(uis.surv~ivhx_2, type="kaplan-meier",data=uis, conf.type="log-log")
plot(uis.km.ll.ivhx2, conf.int=F, xlab="Tiempo en dias", ylab="Supervivencia",  col=1:2,lab=c(10,10,7), cex=2, lty=1:2)
legend("topright", legend=c("Nunca / Hace tiempo", "Reciente"), lty=1:2, col=1:2)

# Pruebas de hipotesis alpha = 0.05
survdiff(uis.surv ~ treat, data=uis)
survdiff(uis.surv ~ hercoc, data=uis)
survdiff(uis.surv ~ ivhx, data=uis)

# Comparaciones multiples para ivhx
pairwise_survdiff(
  Surv(time, censor) ~ ivhx,
  data = uis,
  p.adjust.method = "holm", # Método de corrección
)