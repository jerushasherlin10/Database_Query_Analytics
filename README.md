# Machine Learning for Database Query Analytics Workloads

## Project overview
This project studies the UCI Query Analytics Workloads Dataset. The main goal is to model the aggregate results of spatial database queries using regression. **R is the primary language** for data preparation, exploratory analysis, model training, and evaluation. Python is used only for secondary validation and visualization utilities.

## Dataset
Source: [UCI Query Analytics Workloads Dataset (ID 493)](https://archive.ics.uci.edu/dataset/493/query+analytics+workloads+dataset)  
DOI: [10.24432/C50W4C](https://doi.org/10.24432/C50W4C)  
License: CC BY 4.0. Please cite the dataset creator, Christos Anagnostopoulos, and the UCI repository when reusing the data.

The downloaded archive contains:

- `Radius-Queries.csv`: X-coordinate, Y-coordinate, and radius. This file has query inputs but no associated target in the provided file.
- `Radius-Queries-Count.csv`: X-coordinate, Y-coordinate, radius, and returned incident count.
- `Range-Queries-Aggregates.csv`: query ID, X/Y coordinates, X/Y ranges, count, sum of arrests, and average beat.

The project predicts the available targets: radius-query count; range-query count, sum, and average. It does **not** claim to predict query execution time.

## Repository structure

```text
Database_Query_Analytics/
├── README.md
├── requirements.R
├── requirements.txt
├── data/
│   ├── raw/                 # Original downloaded CSV files
│   └── processed/           # Created by the R preprocessing script
├── R/
│   ├── 01_data_preprocessing.R
│   ├── 02_exploratory_analysis.R
│   ├── 03_train_models.R
│   └── 04_model_evaluation.R
├── Python/
│   ├── data_validation.py
│   └── visualization.py
├── results/
│   ├── models/               # Saved R models
│   └── plots/
└── report/
```

## Requirements
- R (recommended: current release)
- Python 3.9+
- R packages: `ggplot2`, `rpart`, `ranger`
- Python packages: `pandas`, `matplotlib`

Install R packages in RStudio:

```r
source("requirements.R")
```

Install Python packages in the VS Code terminal:

```bash
python -m pip install -r requirements.txt
```

## Run the project
Run commands from the project root directory.

1. Put the three original CSV files in `data/raw/`.
2. In RStudio, open the project folder (or set the working directory to the project root) and run:

```r
source("requirements.R")
source("R/01_data_preprocessing.R")
source("R/02_exploratory_analysis.R")
source("R/03_train_models.R")
source("R/04_model_evaluation.R")
```

3. In the VS Code terminal, run the supporting Python checks:

```bash
python Python/data_validation.py
python Python/visualization.py
```

## Methodology
- A fixed random seed is used for reproducibility.
- Each supervised task uses an 80/20 train/test split.
- Models: multiple linear regression, regression tree, and random forest.
- Count and sum targets are modeled on a `log1p` scale to reduce the effect of right-skew; predictions are transformed back before metrics are calculated.
- Metrics: RMSE, MAE, and R-squared, calculated on the original target scale.
- The 157 missing average values in the supplied range-query CSV occur where `count = 0`; average is undefined for an empty result. Those rows are excluded only from the average-target task, not from count or sum tasks.

## Important data note
The first two CSVs have no header row. The R preprocessing script assigns their documented column names. The range-query CSV includes an initial index column, which is retained as `query_id` and not used as a predictor.

## Citation
Anagnostopoulos, C. (2018). *Query Analytics Workloads Dataset*. UCI Machine Learning Repository. https://doi.org/10.24432/C50W4C.
