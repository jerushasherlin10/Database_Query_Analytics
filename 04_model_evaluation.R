# 04_model_evaluation.R
# Read the saved model comparison and identify the best model per task by RMSE.
root <- normalizePath(getwd(), winslash = "/")
results_path <- file.path(root, "results", "model_comparison.csv")
if (!file.exists(results_path)) stop("Run R/03_train_models.R before evaluation.")
results <- read.csv(results_path)
results <- results[order(results$task, results$RMSE), ]
best <- do.call(rbind, lapply(split(results, results$task), function(x) x[1, ]))
write.csv(best, file.path(root, "results", "best_models_by_task.csv"), row.names = FALSE)
print(best)
message("Evaluation summary saved to results/best_models_by_task.csv.")
