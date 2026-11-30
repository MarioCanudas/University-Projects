library(MASS)
library(graphics)
library(lattice)
library(foreign)
library(survival)
library(splines)
library(KMsurv)
require(grDevices)
library(stats)
#library(coin)  #SurvTest
library(mvtnorm)
library(modeltools)
library(stats4)
library(dplyr)
library(ggfortify)
library(mnormt)
library(survminer)
library(survMisc)
library(ggplot2)
library(flexsurv)

data("larynx")
head(larynx)
print(larynx)
str(larynx)

attach(larynx)

larynx.surv<-Surv(larynx$time, larynx$delta)

laryn.km<-survfit(larynx.surv~1, type="kaplan-meier",data=larynx, conf.type="log-log")
laryn.km<-survfit(larynx.surv~1, type="kaplan-meier",data=larynx, conf.type="plain")

plot(laryn.km, conf.int=T, xlab="Tiempo en años", ylab="Supervivencia",  col=2)

laryn.km.stage<-survfit(larynx.surv~stage, type="kaplan-meier",data=larynx, conf.type="log-log")

plot(laryn.km.stage, conf.int=F, xlab="Tiempo en años", ylab="Supervivencia",  col=1:4,lab=c(10,10,7), cex=2, lty=1:4)
legend("topright", legend=c("I", "II", "III", "IV"), lty=1:4, col=1:4)

print(laryn.km.stage,print.rmean = TRUE)

survdiff(larynx.surv ~ stage, data = larynx, rho = 1) 

survdiff(larynx.surv ~ stage,data = larynx,subset=(stage==1|stage==2),rho=1)

survdiff(larynx.surv ~ stage,data = larynx,subset=(stage==1|stage==3),rho=1)
survdiff(larynx.surv ~ stage,data = larynx,subset=(stage==1|stage==4),rho=1)




larynx$stage <- factor(larynx$stage)
pairwise_survdiff(Surv(time, delta)~stage, data = larynx, p.adjust.method = "bonferroni", rho = 1)

larynx4<-larynx[stage==4,]
larynx1<-larynx[stage==c(1,2,3), ]

# larynx4

larynx4.surv<-Surv(larynx4$time,larynx4$delta)
larynx4.km<-survfit(larynx4.surv~1, type="kaplan-meier",data=larynx4)

dists <- c("exp", "weibull", "lnorm", "gamma", "llogis", "pareto")

# La versión actual de survMisc ya no exporta PPlot: se usa el gráfico base.
plot(larynx4.km, main = "Kaplan-Meier etapa IV")


yl<-log(larynx4.km$time)
styl<-(yl-mean(yl))/sd(yl)
qqnorm(styl, pch=16, main="Papel de Probabilidad LogNormal")


# Papel de probabilidad Loglogistico
ss<- -log(larynx4.km$surv/(1-larynx4.km$surv))
st<-log(larynx4.km$time)
plot(st,ss, pch=16, col=4, main="Papel de Probabilidad LogLogistico")


# AJuste de Modelos

ajuste.w<- flexsurvreg(Surv(larynx4$time,larynx4$delta) ~ 1, data = larynx4, dist = "weibull") 
ajuste.w

ajuste.ln<- flexsurvreg(Surv(larynx4$time,larynx4$delta) ~ 1, data = larynx4, dist = "lnorm") 
ajuste.ln

ajuste.g<- flexsurvreg(Surv(larynx4$time,larynx4$delta) ~ 1, data = larynx4, dist = "gamma") 
ajuste.g

ajuste.l<- flexsurvreg(Surv(larynx4$time,larynx4$delta) ~ 1, data = larynx4, dist = "llogis") 
ajuste.l


ajuste.weibull.1<- flexsurvreg(Surv(larynx1$time,larynx1$delta) ~ 1, data = larynx1, dist = "weibull") 
ajuste.weibull.1
ajuste.loglogis.1<- flexsurvreg(Surv(larynx1$time,larynx1$delta) ~ 1, data = larynx1, dist = "llogis") 
ajuste.loglogis.1

alfa<-exp(ajuste.w$coeff)
ajuste.w$var

# survreg's scale = 1/(rweibull shape)
# survreg's intercept = log(rweibull scale)

# prob4Logistico <- flexsurvreg(Surv())  # pendiente: faltaba completar la fórmula