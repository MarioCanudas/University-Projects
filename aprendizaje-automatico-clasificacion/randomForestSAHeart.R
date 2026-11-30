library(randomForest)
library(caret)
library(pROC)

set.seed (2024)

calcular_metricas_cm <- function(modelo_o_matriz, datos_test = NULL, var_objetivo = NULL, clase_positiva = "Si") {
  
  # Soporta tanto objetos 'randomForest' como 'train' de caret
  if (inherits(modelo_o_matriz, c("randomForest", "train"))) {
    if (is.null(datos_test)) {
      stop("Debes proporcionar 'datos_test' al evaluar un modelo.")
    }
    
    # Extrae automáticamente la variable objetivo de la fórmula si no se indica
    if (is.null(var_objetivo)) {
      var_objetivo <- all.vars(formula(modelo_o_matriz))[1]
    }
    
    pred <- predict(modelo_o_matriz, newdata = datos_test)
    real <- datos_test[[var_objetivo]]
    cm <- table(Predicho = pred, Real = real)
    
  } else if (is.table(modelo_o_matriz) || is.matrix(modelo_o_matriz)) {
    cm <- modelo_o_matriz
  } else {
    stop("El primer argumento debe ser un objeto 'randomForest', 'train' (caret) o una matriz de confusión.")
  }
  
  niveles <- colnames(cm)
  clase_negativa <- setdiff(niveles, clase_positiva)
  
  TP <- cm[clase_positiva, clase_positiva]
  TN <- cm[clase_negativa, clase_negativa]
  FP <- cm[clase_positiva, clase_negativa]
  FN <- cm[clase_negativa, clase_positiva]
  N  <- sum(cm)
  
  accuracy      <- (TP + TN) / N
  precision     <- TP / (TP + FP)
  sensibilidad  <- TP / (TP + FN)
  especificidad <- TN / (TN + FP)
  f1            <- 2 * (precision * sensibilidad) / (precision + sensibilidad)
  
  cat("\n==================================================\n")
  cat("            MATRIZ DE CONFUSIÓN                   \n")
  cat("==================================================\n")
  print(cm)
  cat("\n--------------------------------------------------\n")
  cat("            MÉTRICAS DE RENDIMIENTO               \n")
  cat("--------------------------------------------------\n")
  cat(sprintf(" Exactitud (Accuracy):  %.4f  (%.2f%%)\n", accuracy, accuracy * 100))
  cat(sprintf(" Precisión (Precision): %.4f  (%.2f%%)\n", precision, precision * 100))
  cat(sprintf(" Sensibilidad (Recall): %.4f  (%.2f%%)\n", sensibilidad, sensibilidad * 100))
  cat(sprintf(" Especificidad:        %.4f  (%.2f%%)\n", especificidad, especificidad * 100))
  cat(sprintf(" F1-Score:             %.4f\n", f1))
  cat("==================================================\n\n")
  
  invisible(list(
    matriz_confusion = cm,
    accuracy = accuracy,
    precision = precision,
    sensibilidad = sensibilidad,
    especificidad = especificidad,
    f1 = f1
  ))
}

# Resumen compacto de métricas a partir de probabilidades predichas.
metricas <- function(real, prob, umbral = 0.5) {
  pred <- factor(ifelse(prob >= umbral, "Si", "No"), levels = levels(real))
  cm <- table(Predicho = pred, Real = real)
  tp <- cm["Si", "Si"]; tn <- cm["No", "No"]
  fp <- cm["Si", "No"]; fn <- cm["No", "Si"]
  c(
    AUC = as.numeric(pROC::auc(real, prob)),
    Exactitud = (tp + tn) / sum(cm),
    Sensibilidad = tp / (tp + fn),
    Especificidad = tn / (tn + fp)
  )
}


datos <- read.csv("SAheart.csv")

datos$famhist <- factor(datos$famhist)
datos$chd <- factor(datos$chd, levels = c(0, 1), labels = c("No", "Si"))

train.size = 0.7
indices <- sample(seq_len(nrow(datos)), size = floor(train.size * nrow(datos)))

train <- datos[indices, ]
test  <- datos[-indices, ]

p <- ncol ( train ) - 1 # numero de predictores

# Train - test
rf <- randomForest ( chd ~ ., data = train ,
                     ntree = 500 ,
                     mtry = floor ( sqrt ( p)) , # sqrt (p) en clasificacion
                     importance = TRUE )

print (rf) # error OOB y matriz de confusion OOB
plot (rf) # error OOB vs numero de arboles
calcular_metricas_cm(rf, datos_test = test, var_objetivo = "chd")

# Todos los datos
rf.all <- randomForest ( chd ~ ., data = datos ,
                     ntree = 500 ,
                     mtry = floor ( sqrt ( p)) , # sqrt (p) en clasificacion
                     importance = TRUE )

print (rf.all) # error OOB y matriz de confusion OOB
plot (rf.all) # error OOB vs numero de arboles

# Bagging = bosque aleatorio con mtry = p ( todas las variables )
# train - test
bag <- randomForest ( chd ~ . , data = train , ntree = 500 , mtry = p)

print ( bag )
calcular_metricas_cm(bag, datos_test = test, var_objetivo = "chd")

# todos los datos
bag.all <- randomForest ( chd ~ . , data = datos , ntree = 500 , mtry = p)

print( bag.all )

# Validación cruzada y grid para determinar mtry optimo
# train - test
ctrl <- trainControl ( method = "cv", number = 5,
                       classProbs = TRUE ,
                       summaryFunction = twoClassSummary ) 

rf_cv <- train( chd ~ ., data = train , method = "rf",
                 metric = "ROC", trControl = ctrl ,
                 tuneGrid = expand.grid ( mtry = 1:9) ,
                 ntree = 500)

print (rf_cv )
plot (rf_cv ) # AUC de CV par

calcular_metricas_cm(rf_cv, datos_test = test, var_objetivo = "chd")

importance (rf) # MeanDecreaseAccuracy y MeanDecreaseGini
varImpPlot (rf , main = " Importancia de variables ")

# todos los datos
rf_cv.all <- train( chd ~ ., data = datos , method = "rf",
                metric = "ROC", trControl = ctrl ,
                tuneGrid = expand.grid ( mtry = 1:9) ,
                ntree = 500)

print (rf_cv.all )
plot (rf_cv.all ) # AUC de CV par

# Evaluacion en el conjunto de prueba ( una sola vez )
prob_rf <- predict(rf , newdata = test , type = "prob")[, "Si"]
prob_bag <- predict(bag , newdata = test , type = "prob")[, "Si"]

round( rbind( Bagging = metricas( test$chd , prob_bag ) ,
                RF = metricas( test$chd , prob_rf) ) , 4)