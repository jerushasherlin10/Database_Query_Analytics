# 02_exploratory_analysis.R
# Generate descriptive summaries and plots from the processed data.
if (!requireNamespace("ggplot2", quietly = TRUE)) stop("Run source('requirements.R') first.")
library(ggplot2)
root <- normalizePath(getwd(), winslash = "/")
data_dir <- file.path(root, "data", "processed")
plot_dir <- file.path(root, "results", "plots")
dir.create(plot_dir, recursive = TRUE, showWarnings = FALSE)

radius_count <- read.csv(file.path(data_dir, "radius_queries_count.csv"))
range_data <- read.csv(file.path(data_dir, "range_queries_aggregates.csv"))

write.csv(summary(radius_count), file.path(root, "results", "radius_count_summary.csv"))
write.csv(summary(range_data[c("x", "y", "x_range", "y_range", "count", "sum", "avg")]),
          file.path(root, "results", "range_summary.csv"))

p1 <- ggplot(radius_count, aes(x = radius, y = count)) +
  geom_point(alpha = 0.25) +
  labs(title = "Radius Query: Radius vs. Returned Count", x = "Radius", y = "Count") +
  theme_minimal()
ggsave(file.path(plot_dir, "radius_vs_count.png"), p1, width = 8, height = 5, dpi = 150)

p2 <- ggplot(range_data, aes(x = x_range, y = count)) +
  geom_point(alpha = 0.15) +
  labs(title = "Range Query: X-range vs. Returned Count", x = "X range", y = "Count") +
  theme_minimal()
ggsave(file.path(plot_dir, "x_range_vs_count.png"), p2, width = 8, height = 5, dpi = 150)

p3 <- ggplot(range_data[!is.na(range_data$avg), ], aes(x = avg)) +
  geom_histogram(bins = 40, color = "white") +
  labs(title = "Distribution of Average Beat", x = "Average", y = "Frequency") +
  theme_minimal()
ggsave(file.path(plot_dir, "average_distribution.png"), p3, width = 8, height = 5, dpi = 150)
message("Exploratory analysis complete. Plots saved to results/plots/.")
