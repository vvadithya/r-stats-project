# R/survival_analysis.R
# Survival analysis using the survival package

library(survival)

#' Run survival analysis (Kaplan-Meier and Log-rank test)
#'
#' @param data A data frame containing the variables
#' @param time_var Character string for the time variable name
#' @param event_var Character string for the event indicator variable name
#' @param group_var Character string for the grouping variable name
#' @return A list containing the survfit object, survdiff object, and formula
run_survival_analysis <- function(data, time_var, event_var, group_var) {
  # Construct formula dynamically
  formula_str <- paste("Surv(", time_var, ",", event_var, ") ~", group_var)
  surv_formula <- as.formula(formula_str)
  
  # Fit Kaplan-Meier curves
  surv_fit <- survfit(surv_formula, data = data)
  
  # Run log-rank test
  surv_diff <- survdiff(surv_formula, data = data)
  
  return(list(
    surv_fit = surv_fit,
    surv_diff = surv_diff,
    surv_formula = surv_formula
  ))
}

#' Plot Kaplan-Meier survival curves
#'
#' @param surv_fit A survfit object
#' @param title Plot title
#' @param filename File path to save the plot (PNG)
plot_survival_curve <- function(surv_fit, title, filename) {
  # Define colors based on number of strata
  n_strata <- length(surv_fit$strata)
  if (n_strata == 0) n_strata <- 1 # No strata
  colors <- rainbow(n_strata)
  
  png(filename, width = 800, height = 600, res = 100)
  
  # Plot using base R
  plot(surv_fit, 
       col = colors, 
       lty = 1, 
       lwd = 2,
       main = title,
       xlab = "Follow-up Days",
       ylab = "Survival Probability",
       mark.time = TRUE)
  
  # Add legend if strata exist
  if (!is.null(surv_fit$strata)) {
    strata_names <- gsub(".*=", "", names(surv_fit$strata))
    legend("bottomleft", 
           legend = strata_names, 
           col = colors, 
           lty = 1, 
           lwd = 2,
           bty = "n")
  }
  
  dev.off()
}

#' Format survival analysis summary
#'
#' @param surv_fit A survfit object
#' @param surv_diff A survdiff object
#' @return A formatted summary character string
format_survival_summary <- function(surv_fit, surv_diff) {
  # Extract median survival times
  medians <- capture.output(print(surv_fit))
  
  # Calculate p-value from survdiff
  p_val <- pchisq(surv_diff$chisq, length(surv_diff$n) - 1, lower.tail = FALSE)
  
  summary_text <- paste(
    "Survival Analysis Summary:\n",
    "-------------------------\n",
    "Median Survival Times:\n",
    paste(medians, collapse = "\n"),
    "\n\nLog-rank Test:\n",
    "Chi-squared statistic: ", round(surv_diff$chisq, 2), "\n",
    "Degrees of Freedom: ", length(surv_diff$n) - 1, "\n",
    "p-value: ", format.pval(p_val, eps = 0.001), "\n",
    sep = ""
  )
  
  return(summary_text)
}
