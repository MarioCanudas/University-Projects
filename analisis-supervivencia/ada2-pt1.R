# ADA 2 pt1
library(survival)

uis <- read.csv("uis.csv")
uis <- na.exclude(uis)
uis$los <- NULL
uis$id <- NULL
uis$ivhxnuevo <- NULL

str(uis)

d0 <- transform(uis,
                event = as.integer(censor == 1),
                hercoc = factor(hercoc, levels = c(1, 2, 3, 4),
                                labels = c("Heroína y cocaína", 
                                           "Solo heroína", 
                                           "Solo cocaína", 
                                           "Ninguna")),
                ivhx = factor(ivhx, levels = c(1, 2, 3),
                              labels = c("Nunca", 
                                         "Hace un tiempo", 
                                         "Reciente")),
                race = factor(race, levels = c(0, 1),
                              labels = c("Blanco", "Otros")),
                treat = factor(treat, levels = c(0, 1),
                               labels = c("Corto", "Largo")),
                site = factor(site, levels = c(0, 1),
                              labels = c("A", "B"))
)

vars <- c("time", "event", "age", "becktota", "hercoc", 
          "ivhx", "ndrugtx", "race", "treat", "site")

d <- d0[complete.cases(d0[, vars]), vars]

d$hercoc <- relevel(d$hercoc, ref = "Ninguna")
d$ivhx   <- relevel(d$ivhx, ref = "Nunca")
d$race   <- relevel(d$race, ref = "Blanco")
d$treat  <- relevel(d$treat, ref = "Corto")
d$site   <- relevel(d$site, ref = "A")

fit_full <- coxph(
  Surv(time, event) ~ ., data = d, ties="efron", x=TRUE
)
summary(fit_full)


fit_back <- step(
  fit_full, direction = "backward", trace = 1, k = 2
)
formula(fit_back)
AIC(fit_full, fit_back)
summary(fit_back)
