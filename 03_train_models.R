# 03_train_models.R
# Train regression models using R as the primary training pipeline.
# Targets: radius-query count; range-query count, sum, and average.
if (!requireNamespace("rpart", quietly = TRUE) || !requireNamespace("ranger", quietly = TRUE)) {
  stop("Run source('requirements.R') first to install rpart and ranger.")
}
library(rpart)
library(ranger)
set.seed(525)
root <- normalizePath(getwd(), winslash = "/")
data_dir <- file.path(root, "data", "processed")
model_dir <- file.path(root, "results", "models")
dir.create(model_dir, recursive = TRUE, showWarnings = FALSE)

radius <- read.csv(file.path(data_dir, "radius_queries_count.csv"))
range <- read.csv(file.path(data_dir, "range_queries_aggregates.csv"))

# Use a fixed 80/20 split. For count/sum targets, fit on log1p scale to reduce
# the influence of highly skewed large values; report metrics on original scale.
regression_metrics <- function(actual, predicted) {
  data.frame(
    RMSE = sqrt(mean((actual - predicted)^2)),
    MAE = mean(abs(actual - predicted)),
    R_squared = if (stats::var(actual) == 0) NA_real_ else
      1 - sum((actual - predicted)^2) / sum((actual - mean(actual))^2)
  )
}

fit_task <- function(data, target, predictors, task_name, log_target = FALSE) {
  keep <- complete.cases(data[, c(target, predictors), drop = FALSE])
  dat <- data[keep, c(target, predictors), drop = FALSE]
  dat <- dat[is.finite(dat[[target]]), , drop = FALSE]
  n <- nrow(dat)
  train_idx <- sample(seq_len(n), size = floor(0.8 * n))
  train <- dat[train_idx, , drop = FALSE]
  test <- dat[-train_idx, , drop = FALSE]
  if (log_target && any(train[[target]] < 0)) stop("Negative target cannot use log1p.")
  train$.target <- if (log_target) log1p(train[[target]]) else train[[target]]
  test_actual <- test[[target]]
  model_data <- train[, c(".target", predictors), drop = FALSE]
  names(model_data)[1] <- target
  formula <- stats::reformulate(predictors, response = target)

  models <- list(
    Linear_Regression = stats::lm(formula, data = model_data),
    Decision_Tree = rpart::rpart(formula, data = model_data, method = "anova",
                                 control = rpart.control(cp = 0.001, maxdepth = 12)),
    Random_Forest = ranger::ranger(formula, data = model_data, num.trees = 300,
                                   mtry = max(1, floor(sqrt(length(predictors)))),
                                   seed = 525, num.threads = 2)
  )
  rows <- list()
  for (model_name in names(models)) {
    model <- models[[model_name]]
    pred <- if (model_name == "Random_Forest") {
      predict(model, data = test[, predictors, drop = FALSE])$predictions
    } else {
      as.numeric(predict(model, newdata = test[, predictors, drop = FALSE]))
    }
    if (log_target) pred <- pmax(0, expm1(pred))
    pred <- pmax(0, pred)
    metrics <- regression_metrics(test_actual, pred)
    rows[[model_name]] <- data.frame(task = task_name, model = model_name,
                                     n_train = nrow(train), n_test = nrow(test), metrics)
    saveRDS(model, file.path(model_dir, paste0(task_name, "_", model_name, ".rds")))
  }
  do.call(rbind, rows)
}

results <- rbind(
  fit_task(radius, "count", c("x", "y", "radius"), "radius_count", TRUE),
  fit_task(range, "count", c("x", "y", "x_range", "y_range"), "range_count", TRUE),
  fit_task(range, "sum", c("x", "y", "x_range", "y_range"), "range_sum", TRUE),
  fit_task(range, "avg", c("x", "y", "x_range", "y_range"), "range_avg", FALSE)
)
write.csv(results, file.path(root, "results", "model_comparison.csv"), row.names = FALSE)
print(results)
message("Model training complete. See results/model_comparison.csv and results/models/.")
