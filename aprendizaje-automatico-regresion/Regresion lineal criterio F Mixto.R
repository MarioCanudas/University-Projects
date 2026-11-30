source("forward_selection_F_mixed.R")

# EJEMPLO

mtcars$cyl  <- factor(mtcars$cyl)
mtcars$gear <- factor(mtcars$gear)

resultado <- forward_selection_F_mixed(
  mpg ~ disp + hp + wt + gear+cyl,
  data = mtcars,
  alpha = 0.074
)

resultado$formula_final
summary(resultado$modelo_final)
