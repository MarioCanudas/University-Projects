library(xgboost)
library(caret)

set.seed(42)

SAHeart <- read.csv("SAHeart.csv")
str(SAHeart)

SAHeart$row.names <- NULL
SAHeart$famhist <- factor(SAHeart$famhist)
SAHeart$chd <- factor(SAHeart$chd, levels = c(1, 0), labels = c("Si", "No"))
 
indices_train = sample(1:nrow(SAHeart), size = 0.8 * nrow(SAHeart))

train <- SAHeart[indices_train, ]
test <- SAHeart[-indices_train, ]

X_train <- model.matrix(chd ~ . -1, data = train)
X_test <- model.matrix(chd ~ . -1, data = test)
y_train <- as.numeric( train $ chd == "Si")
y_test <- test$chd

dtrain <- xgb.DMatrix ( X_train , label = y_train )

params <- list(objective = "binary:logistic", eval_metric = "auc",
                eta = 0.05 , max_depth = 3, subsample = 0.8 ,
                colsample_bytree = 0.8 , min_child_weight = 1, gamma = 0)

cv <- xgb.cv(params = params , data = dtrain , nrounds = 1000 , nfold = 10 ,
                 stratified = TRUE , verbose = 0)

mejor_ronda <- which.max (cv$evaluation_log$test_auc_mean)
mejor_ronda

max(cv$evaluation_log$test_auc_mean) 

modelo_xgb <- xgb.train(params = params , data = dtrain , nrounds = mejor_ronda)

imp <- xgb.importance(model = modelo_xgb)
print(imp)

xgb.plot.importance(imp)

prob_xgb <- predict( modelo_xgb , X_test )

umbral <- 0.5

pred_clase <- ifelse(prob_xgb > umbral, "Si", "No")
pred_clase <- factor(pred_clase, levels = c("Si", "No"))

cm <- confusionMatrix(data = pred_clase, reference = y_test, positive = "Si")
cm

rejilla <- expand.grid(
  max_depth = c(2, 3, 4, 6),
  eta = c(0.02, 0.05, 0.1),
  subsample = c(0.7, 0.9)
)

res <- lapply(seq_len(nrow(rejilla)), function(i) {
  p <- modifyList(params, as.list(rejilla[i, ]))
  set.seed(42)
  cv <- xgb.cv(
    params = p,
    data = dtrain,
    nrounds = 1000,
    nfold = 10,
    stratified = TRUE,
    metrics = "auc",
    verbose = 0
  )
  data.frame(
    rejilla[i, ],
    ronda = which.max(cv$evaluation_log$test_auc_mean),
    auc_cv = max(cv$evaluation_log$test_auc_mean)
  )
})

res <- do.call(rbind, res)
head(res[order(-res$auc_cv), ], 5)
