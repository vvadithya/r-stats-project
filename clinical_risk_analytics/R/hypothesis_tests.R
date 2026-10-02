# hypothesis_tests.R

#' Run Two-Sample T-Test
#'
#' @param data A data frame
#' @param outcome String name of the numeric outcome variable
#' @param group String name of the grouping variable (2 levels)
#' @return A htest object from t.test
run_t_test <- function(data, outcome, group) {
  formula_str <- paste(outcome, "~", group)
  res <- t.test(as.formula(formula_str), data = data)
  return(res)
}

#' Run One-Way ANOVA
#'
#' @param data A data frame
#' @param outcome String name of the numeric outcome variable
#' @param group String name of the grouping variable (>2 levels)
#' @return An object of class aov or summary thereof
run_anova <- function(data, outcome, group) {
  formula_str <- paste(outcome, "~", group)
  res <- aov(as.formula(formula_str), data = data)
  return(res)
}

#' Compute Correlation and Covariance Matrices
#'
#' @param data A data frame
#' @param vars Character vector of numeric variable names
#' @return A list containing correlation and covariance matrices
correlation_matrix <- function(data, vars) {
  sub_data <- data[, vars, drop = FALSE]
  
  # Remove rows with NA values for robust computation
  sub_data <- na.omit(sub_data)
  
  cor_mat <- cor(sub_data, method = "pearson")
  cov_mat <- cov(sub_data)
  
  return(list(cor = cor_mat, cov = cov_mat))
}

#' Run All Hypothesis Tests
#'
#' @param data A data frame containing the necessary variables
#' @return A list with all test results and matrices
run_all_tests <- function(data) {
  # Run t-test: Biomarker_A by Treatment
  t_res <- run_t_test(data, "Biomarker_A", "Treatment")
  
  # Run ANOVA: Biomarker_A by Disease_Severity
  aov_res <- run_anova(data, "Biomarker_A", "Disease_Severity")
  
  # Compute correlation and covariance matrices
  vars_to_correlate <- c("Age", "BMI", "Blood_Pressure", 
                         "Biomarker_A", "Biomarker_B", 
                         "Comorbidity_Count", "Treatment_Duration")
  
  matrices <- correlation_matrix(data, vars_to_correlate)
  
  return(list(
    t_test = t_res,
    anova = aov_res,
    cor_matrix = matrices$cor,
    cov_matrix = matrices$cov
  ))
}
