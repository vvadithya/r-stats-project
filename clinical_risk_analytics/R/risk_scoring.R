#' Calculate clinical risk scores and risk groups
#'
#' @param data A data frame containing patient data
#' @return The data frame with Risk_Score and Risk_Group columns added
calculate_risk_score <- function(data) {
  # Calculate risk score points based on clinical rules
  age_points <- ifelse(data$Age > 60, 1, 0)
  bmi_points <- ifelse(data$BMI > 30, 1, 0)
  severity_points <- ifelse(data$Disease_Severity == 'Severe', 2, 0)
  
  median_bio <- median(data$Biomarker_A, na.rm = TRUE)
  bio_points <- ifelse(data$Biomarker_A > median_bio, 2, 0)
  
  comorbidity_points <- ifelse(data$Comorbidity_Count >= 3, 2, 0)
  smoking_points <- ifelse(data$Smoking_Status == 'Current', 1, 0)
  hospitalised_points <- ifelse(data$Hospitalised == 1, 2, 0)
  
  # Sum the points to create Risk_Score
  data$Risk_Score <- age_points + bmi_points + severity_points + 
                     bio_points + comorbidity_points + smoking_points + 
                     hospitalised_points
  
  # Assign categorical risk groups based on total score
  data$Risk_Group <- ifelse(data$Risk_Score <= 2, 'Low',
                            ifelse(data$Risk_Score <= 5, 'Moderate', 'High'))
  
  # Convert to ordered factor
  data$Risk_Group <- factor(data$Risk_Group, 
                            levels = c('Low', 'Moderate', 'High'), 
                            ordered = TRUE)
  
  return(data)
}

#' Summarize patient data by risk group
#'
#' @param data A data frame with Risk_Group column
#' @return A summary data frame with aggregate metrics
summarize_risk_groups <- function(data) {
  # Compute counts and percentages
  counts <- table(data$Risk_Group)
  res <- data.frame(
    Risk_Group = names(counts),
    Count = as.integer(counts),
    Percentage = as.numeric(counts / sum(counts) * 100),
    stringsAsFactors = FALSE
  )
  
  # Compute means for continuous and binary variables
  # Assuming Death_Status represents death (0 or 1)
  aggs <- aggregate(cbind(Age, BMI, Hospitalised, Death) ~ Risk_Group, 
                    data = data, 
                    FUN = mean, 
                    na.rm = TRUE)
  
  # Merge summaries
  res <- merge(res, aggs, by = "Risk_Group", all.x = TRUE)
  
  # Rename columns to match requirements
  colnames(res)[colnames(res) == "Age"] <- "Mean_Age"
  colnames(res)[colnames(res) == "BMI"] <- "Mean_BMI"
  colnames(res)[colnames(res) == "Hospitalised"] <- "Hospitalisation_Rate"
  colnames(res)[colnames(res) == "Death"] <- "Death_Rate"
  
  # Reorder by Risk_Group levels
  res$Risk_Group <- factor(res$Risk_Group, levels = c('Low', 'Moderate', 'High'), ordered = TRUE)
  res <- res[order(res$Risk_Group), ]
  rownames(res) <- NULL
  
  return(res)
}
