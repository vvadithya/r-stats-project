# Descriptive analysis functions for clinical risk analytics

#' Summarize a numeric vector
#' @param x A numeric vector
#' @return A named list of descriptive statistics
summarize_numeric <- function(x) {
  x <- na.omit(x)
  qs <- quantile(x, probs = c(0.25, 0.75), names = FALSE)
  list(
    n = length(x),
    mean = mean(x),
    sd = sd(x),
    median = median(x),
    min = min(x),
    max = max(x),
    Q1 = qs[1],
    Q3 = qs[2]
  )
}

#' Summarize a categorical vector
#' @param x A factor or character vector
#' @return A data.frame with counts and percentages
summarize_categorical <- function(x) {
  x <- na.omit(x)
  counts <- table(x)
  data.frame(
    Level = names(counts),
    Count = as.integer(counts),
    Percentage = as.numeric(prop.table(counts) * 100),
    stringsAsFactors = FALSE
  )
}

#' Compute summary statistics for a numeric variable across groups
#' @param data A data.frame
#' @param variable String naming the numeric variable
#' @param group String naming the grouping variable
#' @return A data.frame of group-level summaries
summarize_groups <- function(data, variable, group) {
  split_data <- split(data[[variable]], data[[group]])
  res <- lapply(names(split_data), function(g) {
    val <- na.omit(split_data[[g]])
    data.frame(
      group = g,
      n = length(val),
      mean = mean(val),
      sd = sd(val),
      median = median(val),
      min = ifelse(length(val) > 0, min(val), NA),
      max = ifelse(length(val) > 0, max(val), NA),
      stringsAsFactors = FALSE
    )
  })
  do.call(rbind, res)
}

#' Create a comprehensive descriptive summary of clinical data
#' @param data A data.frame containing clinical features
#' @return A list containing numeric, categorical, and outcome summaries
create_descriptive_summary <- function(data) {
  num_vars <- c("Age", "BMI", "Blood_Pressure", "Biomarker_A", 
                "Biomarker_B", "Followup_Days", "Treatment_Duration")
  cat_vars <- c("Sex", "Smoking_Status", "Treatment", "Disease_Severity")
  
  numeric_summary <- lapply(num_vars, function(v) {
    if (v %in% names(data)) summarize_numeric(data[[v]]) else NULL
  })
  names(numeric_summary) <- num_vars
  
  categorical_summary <- lapply(cat_vars, function(v) {
    if (v %in% names(data)) summarize_categorical(data[[v]]) else NULL
  })
  names(categorical_summary) <- cat_vars
  
  # Calculate outcome variables if they exist
  calc_rate <- function(v) {
    if (v %in% names(data)) mean(data[[v]] == 1 | data[[v]] == "Yes", na.rm = TRUE) else NA
  }
  calc_mean <- function(v) {
    if (v %in% names(data)) mean(data[[v]], na.rm = TRUE) else NA
  }
  
  outcome_summary <- list(
    Treatment_Response_Rate = calc_rate("Treatment_Response"),
    Hospitalised_Rate = calc_rate("Hospitalised"),
    Death_Rate = calc_rate("Death"),
    Mean_Adverse_Events = calc_mean("Adverse_Events"),
    Mean_Hospitalisations = calc_mean("Hospitalisations")
  )
  
  list(
    numeric = numeric_summary,
    categorical = categorical_summary,
    outcomes = outcome_summary
  )
}
