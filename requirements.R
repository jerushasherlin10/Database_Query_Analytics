# Run this file once in RStudio to install the R packages used by the project.
required_packages <- c("ggplot2", "rpart", "ranger")
missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing_packages) > 0) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}
message("R dependencies are ready.")
