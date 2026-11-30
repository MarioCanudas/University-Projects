forward_selection_F_mixed <- function(formula, data, alpha = 0.05, verbose = TRUE) {
  
  # Extraer variables
  response <- all.vars(formula)[1]
  predictors <- all.vars(formula)[-1]
  
  # Verificar que las variables existan en los datos
  if (!all(c(response, predictors) %in% names(data))) {
    stop("Alguna variable de la fórmula no está en el data frame.")
  }
  
  # Eliminar observaciones con NA en variables relevantes
  data <- na.omit(data[, c(response, predictors)])
  
  # Modelo inicial (nulo)
  current_formula <- as.formula(paste(response, "~ 1"))
  current_model <- lm(current_formula, data = data)
  
  selected_vars <- c()
  remaining_vars <- predictors
  
  if (verbose) {
    cat("Inicio: Modelo nulo\n")
  }
  
  step <- 1
  
  while (length(remaining_vars) > 0) {
    
    p_values <- c()
    models <- list()
    
    for (var in remaining_vars) {
      
      candidate_vars <- c(selected_vars, var)
      
      test_formula <- as.formula(
        paste(response, "~", paste(candidate_vars, collapse = " + "))
      )
      
      test_model <- lm(test_formula, data = data)
      
      # Prueba F parcial (bloque completo si es factor)
      anova_result <- anova(current_model, test_model)
      p_val <- anova_result$`Pr(>F)`[2]
      
      p_values[var] <- p_val
      models[[var]] <- test_model
    }
    
    best_var <- names(which.min(p_values))
    best_p <- min(p_values, na.rm = TRUE)
    
    if (verbose) {
      cat("\nPaso", step, "\n")
      print(p_values)
      cat("Mejor variable:", best_var, 
          "con p-valor =", best_p, "\n")
    }
    
    if (!is.na(best_p) && best_p < alpha) {
      
      selected_vars <- c(selected_vars, best_var)
      remaining_vars <- setdiff(remaining_vars, best_var)
      current_model <- models[[best_var]]
      
      if (verbose) {
        cat("Variable", best_var, "agregada al modelo.\n")
        cat("Modelo actual:", 
            paste(response, "~", paste(selected_vars, collapse = " + ")), "\n")
      }
      
      step <- step + 1
      
    } else {
      
      if (verbose) {
        cat("\nNinguna variable adicional es significativa al nivel alpha =", alpha, "\n")
      }
      break
    }
  }
  
  return(list(
    formula_final = formula(current_model),
    modelo_final = current_model,
    variables_seleccionadas = selected_vars
  ))
}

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
