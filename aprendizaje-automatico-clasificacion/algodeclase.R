library(ggplot2)
library(tidyr)
library(dplyr)
library(GGally)
library(PerformanceAnalytics)

data <- read.csv('SAHeart.csv')
head(data)

data$row.names = NULL
data$famhist = as.factor(data$famhist)

pairs(data, 
      col = ifelse(data$chd == 1, "#E41A1C", "#377EB8"), 
      pch = 19, 
      main = "Matriz de Dispersión de Variables")

data_num <- data[, sapply(data, is.numeric)]
chart.Correlation(data_num, histogram = TRUE, method = "pearson")

data.long <- data %>%
  pivot_longer(cols = -famhist, names_to = "Variable", values_to = "Valor")

ggplot(data.long, aes(x = famhist, y = Valor, fill = famhist)) +
  geom_boxplot(alpha = 0.7, show.legend = FALSE) +
  facet_wrap(~ Variable, scales = "free_y", ncol = 3) +
  theme_minimal() +
  labs(title = "Distribución de variables según Antecedentes Familiares (famhist)",
       x = "famhist",
       y = "Valor") +
  scale_fill_manual(values = c("#4C72B0", "#DD8452"))

modelo <- glm(data$chd ~ ., data=data, family=binomial) 
summary(modelo)

modelo.back <- step(modelo, direction = 'backward')
summary(modelo.back)






