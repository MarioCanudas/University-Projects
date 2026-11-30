library(survival)

data <- read.csv("turnover.csv")
str(data)
# evento: stag
# delta: event

to_factor <- c("stag", "gender", "industry", "profession",
               "traffic", "coach", "head_gender", "greywage",
               "way")

for (col in to_factor) {
  data[[col]] <- as.factor(data[[col]])
}

vars <- names(data)[-c(1, 2)] # Quitamos stag y event

ajustes_uni <- lapply(vars, function(v) {
  f <- as.formula(paste("Surv(stag, event) ~", v))
  coxph(f, data = data, na.action = na.omit)
})
names(ajustes_uni) <- vars

p_valores_num <- sapply(ajustes_uni, function(modelo) {
  summary(modelo)$waldtest["pvalue"]
})

tabla_pvalores <- data.frame(
  Variable = names(p_valores_num),
  P_Valor = formatC(p_valores_num, format = "f", digits = 4),
  Significativo = p_valores_num < 0.05
)

print(tabla_pvalores)
