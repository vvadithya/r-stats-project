# regression_models.R

#' Fit a linear regression model
#' @param data A data frame containing the variables in the model.
#' @param formula A formula object specifying the model.
#' @return A fitted lm object.
fit_linear_model <- function(data, formula) {
  model <- lm(formula = formula, data = data)
  return(model)
}

#' Fit a binary logistic regression model
#' @param data A data frame containing the variables.
#' @param formula A formula object specifying the model.
#' @return A fitted glm object (family = binomial).
fit_logistic_model <- function(data, formula) {
  model <- glm(formula = formula, family = binomial(link = "logit"), data = data)
  return(model)
}

#' Fit a Poisson regression model
#' @param data A data frame containing the variables.
#' @param formula A formula object specifying the model.
#' @return A fitted glm object (family = poisson).
fit_poisson_model <- function(data, formula) {
  model <- glm(formula = formula, family = poisson(link = "log"), data = data)
  return(model)
}

#' Format model summary into text
#' @param model A fitted model object (lm or glm).
#' @param model_name A string representing the name/type of the model.
#' @return A character string of formatted text summary.
format_model_summary <- function(model, model_name) {
  sum_mod <- summary(model)
  coefs <- sum_mod$coefficients
  ci <- suppressMessages(confint(model))
  
  out <- c(
    paste("=== Model Summary:", model_name, "==="),
    paste("Formula:", paste(deparse(formula(model)), collapse = " ")),
    "Coefficients and 95% Confidence Intervals:"
  )
  
  rn <- rownames(coefs)
  for (i in seq_along(rn)) {
    est <- round(coefs[i, 1], 4)
    p_val <- round(coefs[i, 4], 4)
    lower <- round(ci[i, 1], 4)
    upper <- round(ci[i, 2], 4)
    out <- c(out, sprintf("  %-20s: Est = %8.4f, p = %6.4f, CI = [%8.4f, %8.4f]", 
                          rn[i], est, p_val, lower, upper))
  }
  
  if (inherits(model, "glm")) {
    out <- c(out, 
             paste("AIC:", round(sum_mod$aic, 2)),
             paste("Null Deviance:", round(sum_mod$null.deviance, 2)),
             paste("Residual Deviance:", round(sum_mod$deviance, 2)))
  } else if (inherits(model, "lm")) {
    out <- c(out, paste("R-squared:", round(sum_mod$r.squared, 4)))
  }
  
  out <- c(out, "", paste(rep("-", 40), collapse = ""), "")
  return(paste(out, collapse = "\n"))
}

#' Run predefined set of models
#' @param data A data frame with the clinical data.
#' @return A list containing model objects and their formatted summaries.
run_all_models <- function(data) {
  
  f_lin_simple <- as.formula("Biomarker_A ~ Age")
  f_lin_mult <- as.formula("Biomarker_A ~ Age + BMI + Treatment + Disease_Severity")
  f_log <- as.formula("Hospitalised ~ Age + BMI + Disease_Severity + Comorbidity_Count + Biomarker_A + Treatment")
  f_pois <- as.formula("Adverse_Events ~ Age + Treatment + Disease_Severity + Comorbidity_Count")
  
  mod_lin_simple <- fit_linear_model(data, f_lin_simple)
  mod_lin_mult <- fit_linear_model(data, f_lin_mult)
  mod_log <- fit_logistic_model(data, f_log)
  mod_pois <- fit_poisson_model(data, f_pois)
  
  sum_lin_simple <- format_model_summary(mod_lin_simple, "Simple Linear")
  sum_lin_mult <- format_model_summary(mod_lin_mult, "Multiple Linear")
  sum_log <- format_model_summary(mod_log, "Logistic Regression")
  sum_pois <- format_model_summary(mod_pois, "Poisson Regression")
  
  results <- list(
    Models = list(
      Linear_Simple = mod_lin_simple,
      Linear_Multiple = mod_lin_mult,
      Logistic = mod_log,
      Poisson = mod_pois
    ),
    Summaries = list(
      Linear_Simple = sum_lin_simple,
      Linear_Multiple = sum_lin_mult,
      Logistic = sum_log,
      Poisson = sum_pois
    )
  )
  
  return(results)
}
