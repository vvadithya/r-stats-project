# =============================================================================
# Clinical Risk Analytics in a Simulated Patient Cohort
# Main Orchestration Script (CRA-SDD-001)
# =============================================================================
# DISCLAIMER: All patient data in this project is fully synthetic/simulated.
# No real patient information is used. All findings are for educational
# demonstration of biostatistical methods only.
# =============================================================================

# --- Configuration ---
SEED          <- 2026
SAMPLE_SIZE   <- 1000
PROJECT_DIR   <- getwd()
DATA_DIR      <- file.path(PROJECT_DIR, "data")
OUTPUT_DIR    <- file.path(PROJECT_DIR, "output")
TABLES_DIR    <- file.path(OUTPUT_DIR, "tables")
FIGURES_DIR   <- file.path(OUTPUT_DIR, "figures")

# --- Create output directories if absent ---
for (d in c(DATA_DIR, OUTPUT_DIR, TABLES_DIR, FIGURES_DIR)) {
  if (!dir.exists(d)) dir.create(d, recursive = TRUE)
}

# --- Load modules ---
source(file.path(PROJECT_DIR, "R", "data_simulation.R"))
source(file.path(PROJECT_DIR, "R", "data_validation.R"))
source(file.path(PROJECT_DIR, "R", "descriptive_analysis.R"))
source(file.path(PROJECT_DIR, "R", "hypothesis_tests.R"))
source(file.path(PROJECT_DIR, "R", "regression_models.R"))
source(file.path(PROJECT_DIR, "R", "survival_analysis.R"))
source(file.path(PROJECT_DIR, "R", "risk_scoring.R"))
source(file.path(PROJECT_DIR, "R", "visualization.R"))

# --- Step 1: Generate synthetic cohort ---
cat("=== Step 1: Generating synthetic patient cohort ===\n")
set.seed(SEED)
patients <- generate_patients(SAMPLE_SIZE)
cat(sprintf("  Generated %d patients with %d variables.\n", nrow(patients), ncol(patients)))

# --- Step 2: Validate dataset ---
cat("\n=== Step 2: Validating dataset ===\n")
validation <- validate_dataset(patients)
if (!validation$valid) {
  cat("  WARNING: Validation failed. Review messages above.\n")
} else {
  cat("  Dataset passed all validation checks.\n")
}

# --- Step 3: Calculate risk scores and derived variables ---
cat("\n=== Step 3: Calculating risk scores ===\n")
patients <- calculate_risk_score(patients)
cat("  Risk score and risk group columns added.\n")

# --- Step 4: Save simulated dataset ---
cat("\n=== Step 4: Saving simulated dataset ===\n")
write.csv(patients, file.path(DATA_DIR, "patients.csv"), row.names = FALSE)
cat(sprintf("  Saved to %s\n", file.path(DATA_DIR, "patients.csv")))

# --- Step 5: Descriptive analysis ---
cat("\n=== Step 5: Running descriptive analysis ===\n")
descriptive <- create_descriptive_summary(patients)
# Export descriptive summary to CSV
desc_df <- do.call(rbind, lapply(names(descriptive$numeric), function(v) {
  s <- descriptive$numeric[[v]]
  data.frame(Variable = v, N = s$n, Mean = round(s$mean, 2),
             SD = round(s$sd, 2), Median = round(s$median, 2),
             Min = round(s$min, 2), Max = round(s$max, 2))
}))
write.csv(desc_df, file.path(TABLES_DIR, "descriptive_summary.csv"), row.names = FALSE)
cat("  Descriptive summary saved.\n")

# --- Step 6: Hypothesis tests ---
cat("\n=== Step 6: Running hypothesis tests ===\n")
test_results <- run_all_tests(patients)
# Export test results
sink(file.path(OUTPUT_DIR, "statistical_tests.txt"))
cat("=== Statistical Tests Results (Simulated Data) ===\n\n")
cat("--- Two-Sample T-Test: Biomarker_A by Treatment ---\n")
print(test_results$t_test)
cat("\n--- One-Way ANOVA: Biomarker_A by Disease_Severity ---\n")
print(summary(test_results$anova))
cat("\n--- Pearson Correlation Matrix ---\n")
print(round(test_results$cor_matrix, 3))
cat("\n--- Covariance Matrix ---\n")
print(round(test_results$cov_matrix, 3))
sink()
cat("  Statistical tests results saved.\n")

# --- Step 7: Regression models ---
cat("\n=== Step 7: Fitting regression models ===\n")
model_results <- run_all_models(patients)
sink(file.path(OUTPUT_DIR, "model_results.txt"))
cat("=== Regression Model Results (Simulated Data) ===\n\n")
for (txt in model_results$Summaries) {
  cat(txt)
  cat("\n\n")
}
sink()
cat("  Model results saved.\n")

# --- Step 8: Survival analysis ---
cat("\n=== Step 8: Running survival analysis ===\n")
surv_results <- run_survival_analysis(patients, "Followup_Days", "Death", "Risk_Group")
plot_survival_curve(surv_results$surv_fit,
                    "Kaplan-Meier Survival Curve by Risk Group",
                    file.path(FIGURES_DIR, "fig_06_survival_curve.png"))
surv_text <- format_survival_summary(surv_results$surv_fit, surv_results$surv_diff)
sink(file.path(OUTPUT_DIR, "model_results.txt"), append = TRUE)
cat("\n=== Survival Analysis Results (Simulated Data) ===\n\n")
cat(surv_text)
sink()
cat("  Survival analysis complete.\n")

# --- Step 9: Risk group summary ---
cat("\n=== Step 9: Summarizing risk groups ===\n")
risk_summary <- summarize_risk_groups(patients)
write.csv(risk_summary, file.path(TABLES_DIR, "risk_summary.csv"), row.names = FALSE)
cat("  Risk summary saved.\n")

# --- Step 10: Generate visualizations ---
cat("\n=== Step 10: Generating visualizations ===\n")
save_clinical_plots(patients, FIGURES_DIR)
cat("  All figures saved.\n")

# --- Execution Summary ---
cat("\n")
cat("=============================================\n")
cat("  Clinical Risk Analytics - Execution Complete\n")
cat("=============================================\n")
cat(sprintf("  Patients generated: %d\n", nrow(patients)))
cat(sprintf("  Variables: %d\n", ncol(patients)))
cat(sprintf("  Validation: %s\n", ifelse(validation$valid, "PASSED", "FAILED")))
cat(sprintf("  Figures saved: %s\n", FIGURES_DIR))
cat(sprintf("  Tables saved: %s\n", TABLES_DIR))
cat(sprintf("  Model results: %s\n", file.path(OUTPUT_DIR, "model_results.txt")))
cat("  NOTE: All data is SIMULATED. Not for clinical use.\n")
cat("=============================================\n")
