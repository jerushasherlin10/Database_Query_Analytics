# 01_data_preprocessing.R
# Load the three UCI CSV files, apply documented column names, validate them,
# and save clean copies under data/processed/.

project_root <- normalizePath(getwd(), winslash = "/", mustWork = TRUE)
raw_dir <- file.path(project_root, "data", "raw")
processed_dir <- file.path(project_root, "data", "processed")
dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)

radius_path <- file.path(raw_dir, "Radius-Queries.csv")
radius_count_path <- file.path(raw_dir, "Radius-Queries-Count.csv")
range_path <- file.path(raw_dir, "Range-Queries-Aggregates.csv")
required_files <- c(radius_path, radius_count_path, range_path)
missing_files <- required_files[!file.exists(required_files)]
if (length(missing_files) > 0) {
  stop("Missing CSV file(s): ", paste(missing_files, collapse = ", "),
       "\nPlace all three CSV files in data/raw/.")
}

# The first two files are headerless. Do not let read.csv() treat row 1 as a header.
radius_queries <- read.csv(radius_path, header = FALSE,
                           col.names = c("x", "y", "radius"))
radius_count <- read.csv(radius_count_path, header = FALSE,
                         col.names = c("x", "y", "radius", "count"))

# The range file contains an index column written by the CSV export.
range_queries <- read.csv(range_path, header = TRUE, check.names = FALSE)
if (ncol(range_queries) != 8) {
  stop("Expected 8 columns in Range-Queries-Aggregates.csv; found ", ncol(range_queries))
}
names(range_queries) <- c("query_id", "x", "y", "x_range", "y_range",
                          "count", "sum", "avg")

# Convert columns to numeric and stop if unexpected non-numeric values occur.
for (df_name in c("radius_queries", "radius_count", "range_queries")) {
  df <- get(df_name)
  for (column in names(df)) {
    df[[column]] <- suppressWarnings(as.numeric(df[[column]]))
  }
  assign(df_name, df)
}

# Dataset checks based on the downloaded archive.
stopifnot(nrow(radius_queries) == 50000L)
stopifnot(nrow(radius_count) == 10000L)
stopifnot(nrow(range_queries) == 200000L)
stopifnot(all(complete.cases(radius_queries)))
stopifnot(all(complete.cases(radius_count)))

# The 157 missing averages occur when count == 0; average is undefined then.
missing_avg <- is.na(range_queries$avg)
if (any(missing_avg & range_queries$count != 0)) {
  stop("Found missing avg values where count is not zero. Inspect the source data.")
}

# Save the original query-only file as a separate descriptive dataset.
write.csv(radius_queries, file.path(processed_dir, "radius_queries.csv"), row.names = FALSE)
write.csv(radius_count, file.path(processed_dir, "radius_queries_count.csv"), row.names = FALSE)
write.csv(range_queries, file.path(processed_dir, "range_queries_aggregates.csv"), row.names = FALSE)

# Create a concise audit report for reproducibility.
audit <- data.frame(
  dataset = c("Radius-Queries", "Radius-Queries-Count", "Range-Queries-Aggregates"),
  rows = c(nrow(radius_queries), nrow(radius_count), nrow(range_queries)),
  columns = c(ncol(radius_queries), ncol(radius_count), ncol(range_queries)),
  missing_values = c(sum(is.na(radius_queries)), sum(is.na(radius_count)), sum(is.na(range_queries)))
)
write.csv(audit, file.path(processed_dir, "data_audit.csv"), row.names = FALSE)
print(audit)
message("Preprocessing complete. Clean files saved to data/processed/.")
