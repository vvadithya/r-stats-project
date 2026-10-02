# Clinical Risk Analytics in a Simulated Patient Cohort

**An R-Based Biostatistical Analysis Pipeline**

> ⚠️ **DISCLAIMER**: All patient data in this project is **fully synthetic/simulated**.
> No real patient information is used. All findings are for educational demonstration
> of biostatistical methods only and should not be interpreted as clinical evidence.

## Overview

This project implements a complete biostatistical analysis pipeline in R, demonstrating
core statistical methods on a simulated clinical cohort of 1,000 patients. The pipeline
covers data generation, validation, descriptive statistics, hypothesis testing,
regression modelling (linear, logistic, Poisson), survival analysis, and risk scoring.

**Design Document**: CRA-SDD-001 (see `Clinical_Risk_Analytics_Software_Design_Document.docx`)

## Requirements

- **R** (version 4.0 or later recommended)
- **Required package**: `survival` (for Kaplan–Meier analysis)

Install the survival package if not already available:

```r
install.packages("survival")
```

All other functionality uses **base R** only.

## Project Structure

```
clinical_risk_analytics/
├── main.R                          # Orchestration script — run this
├── R/
│   ├── data_simulation.R           # Synthetic patient data generation
│   ├── data_validation.R           # Data quality checks
│   ├── descriptive_analysis.R      # Descriptive statistics
│   ├── hypothesis_tests.R          # T-test, ANOVA, correlation
│   ├── regression_models.R         # Linear, logistic, Poisson models
│   ├── survival_analysis.R         # Kaplan–Meier survival analysis
│   ├── risk_scoring.R              # Rule-based risk scoring
│   └── visualization.R             # Base R figure generation
├── data/
│   └── patients.csv                # Generated simulated cohort
├── output/
│   ├── tables/
│   │   ├── descriptive_summary.csv # Cohort summary statistics
│   │   └── risk_summary.csv        # Risk group breakdown
│   ├── figures/
│   │   ├── fig_01_age_distribution.png
│   │   ├── fig_02_biomarker_treatment.png
│   │   ├── fig_03_severity_boxplot.png
│   │   ├── fig_04_correlation_matrix.png
│   │   ├── fig_05_hospitalization.png
│   │   ├── fig_06_survival_curve.png
│   │   └── fig_07_age_biomarker_scatter.png
│   ├── statistical_tests.txt       # T-test, ANOVA, correlation results
│   └── model_results.txt           # Regression & survival summaries
└── report/
    └── final_report.pdf            # (To be created separately)
```

## How to Run

1. Open a terminal or R console
2. Set your working directory to the `clinical_risk_analytics/` folder
3. Run the main script:

```r
setwd("/path/to/clinical_risk_analytics")
source("main.R")
```

Or from the command line:

```bash
cd clinical_risk_analytics
Rscript main.R
```

The pipeline will:
1. Generate 1,000 synthetic patients using `set.seed(2026)`
2. Validate the dataset structure and consistency
3. Calculate risk scores and risk groups
4. Save the dataset to `data/patients.csv`
5. Run descriptive statistics and export summaries
6. Run hypothesis tests (t-test, ANOVA, correlations)
7. Fit regression models (linear, logistic, Poisson)
8. Run Kaplan–Meier survival analysis
9. Generate and save all figures

## Statistical Methods Used

| Method | Purpose | Module |
|--------|---------|--------|
| Descriptive statistics | Cohort characterisation | `descriptive_analysis.R` |
| Two-sample t-test | Biomarker comparison by treatment | `hypothesis_tests.R` |
| One-way ANOVA | Biomarker comparison by severity | `hypothesis_tests.R` |
| Pearson correlation | Continuous variable associations | `hypothesis_tests.R` |
| Simple linear regression | Biomarker_A ~ Age | `regression_models.R` |
| Multiple linear regression | Biomarker_A ~ Age + BMI + Treatment + Severity | `regression_models.R` |
| Logistic regression | Hospitalised ~ multiple predictors | `regression_models.R` |
| Poisson regression | Adverse_Events ~ multiple predictors | `regression_models.R` |
| Kaplan–Meier survival | Time-to-death by Risk Group | `survival_analysis.R` |
| Rule-based risk score | Composite clinical risk classification | `risk_scoring.R` |

## Reproducibility

- Random seed: `set.seed(2026)`
- Running `main.R` with the same seed produces identical results
- No external data files required — all data is generated programmatically

## Dependencies & Design Decisions

| Decision | Rationale |
|----------|-----------|
| Base R preferred | Aligns with course syllabus; minimises external dependencies |
| `survival` package used | Kaplan–Meier analysis is materially clearer with `survival::Surv()` and `survival::survfit()` |
| ~400–500 executable lines | Matches design document target for academic project scope |
| Simulated data only | Ethical requirement — no real patient data involved |

## Revision History

| Version | Date | Change |
|---------|------|--------|
| 1.0 | 2026-10-03 | Initial implementation per CRA-SDD-001 |
