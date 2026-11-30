library(MASS)
library(ISLR2)


library("PerformanceAnalytics")
library(ggplot2)
library(magrittr)
library(interactions)
library(GGally)
source("forward_selection_F_mixed.R")

## Simple Linear Regression

###
head(Boston)
str(Boston)
attach(Boston)
any(is.na(Boston)) # para checar si tiene NA´s
Boston <- na.omit(Boston)
str(Boston)
# 1.-

chart.Correlation(Boston, histogram=TRUE, pch=19)
ggcorr(Boston, label = TRUE, label_size = 2.9, hjust = 1, layout.exp = 2)
# 2.- 

plot(crim, medv)

# 3.-  se comenta

# 4.- 
plot(lstat, medv, pch=16,cex=0.8, col="blue")

# pch es tipo de punto, cex es tamaño del punto

mod.lstat<-lm(medv~lstat)

std<-rstandard(mod.lstat)
#homocedasticidad
fit<-fitted(mod.lstat)
plot(fit,std,pch=16,col=2)

qqnorm(std, pch=16,col=2)
ks.test(std,'pnorm',0,1)

# 5.- 
mod.loglstat<-lm(medv~log(lstat))


std<-rstandard(mod.loglstat)
#homocedasticidad
fit<-fitted(mod.loglstat)
plot(fit,std,pch=16,col=2)

qqnorm(std, pch=16,col=2)
ks.test(std,'pnorm',0,1)

# 6.- 

# 7.-
chas<-factor(chas)

model_cero <- lm(medv ~ 1, data = Boston)
modelo.completo <- lm(medv ~.,
                     data = Boston)

model_backward <- step(object = modelo.completo, 
                       direction = "backward",
                       trace = T)
summary(model_backward)

resultado <- forward_selection_F_mixed(
  medv ~ crim + zn + indus + chas + nox+ rm +age+dis+ rad + tax +ptratio+lstat,
  data = Boston,
  alpha = 0.05
)

resultado$formula_final
summary(resultado$modelo_final)

# Validación del modelo, enfoque estadístico

std<-rstandard(resultado$modelo_final)
#homocedasticidad
fit<-fitted(resultado$modelo_final)
plot(fit,std,pch=16,col=2)

qqnorm(std, pch=16,col=2)
ks.test(std,'pnorm',0,1)

# Usando train- test

set.seed(1)
train <- sample(c(TRUE, FALSE), nrow(Boston),
                replace = TRUE)
test <- (!train)

data_train <- Boston[train, ]
data_test <- Boston[test, ]

modelocompleto <- lm(medv ~.,
                data = data_train)
summary(modelocompleto)

pred_all <- predict(modelocompleto, newdata = data_test)
library(MLmetrics)
RMSE(y_pred = pred_all ,
     y_true = data_test$medv)
