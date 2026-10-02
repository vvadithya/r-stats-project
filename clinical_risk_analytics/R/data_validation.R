validate_dataset <- function(data) {
  checks <- list()
  messages <- character()
  
  req_cols <- c(
    "Patient_ID", "Age", "Sex", "BMI", "Smoking_Status", "Treatment", 
    "Disease_Severity", "Blood_Pressure", "Biomarker_A", "Biomarker_B", 
    "Comorbidity_Count", "Treatment_Duration", "Treatment_Response", 
    "Adverse_Events", "Hospitalisations", "Hospitalised", "Followup_Days", "Death"
  )
  
  checks$cols_exist <- isTRUE(all(req_cols %in% names(data)))
  checks$no_na <- isTRUE(!anyNA(data))
  
  if (!checks$cols_exist) messages <- c(messages, "Missing required columns.")
  if (!checks$no_na) messages <- c(messages, "Dataset contains missing values.")
  
  if (checks$cols_exist) {
    checks$unique_id <- isTRUE(length(unique(data$Patient_ID)) == nrow(data) && all(data$Patient_ID == 1:nrow(data)))
    checks$age_valid <- isTRUE(is.numeric(data$Age) && all(data$Age >= 18 & data$Age <= 90))
    checks$bmi_valid <- isTRUE(is.numeric(data$BMI) && all(data$BMI >= 15 & data$BMI <= 50))
    checks$bp_valid <- isTRUE(is.numeric(data$Blood_Pressure) && all(data$Blood_Pressure >= 80 & data$Blood_Pressure <= 220))
    
    checks$categorical_valid <- isTRUE(
      all(data$Sex %in% c("Male", "Female")) &&
      all(data$Smoking_Status %in% c("Never", "Former", "Current")) &&
      all(data$Treatment %in% c("Treatment_A", "Treatment_B")) &&
      all(data$Disease_Severity %in% c("Mild", "Moderate", "Severe"))
    )
    
    checks$binary_valid <- isTRUE(all(data$Treatment_Response %in% 0:1) && all(data$Hospitalised %in% 0:1) && all(data$Death %in% 0:1))
    
    is_nn_int <- function(x) is.numeric(x) && all(x >= 0) && all(x == floor(x))
    checks$counts_valid <- isTRUE(is_nn_int(data$Comorbidity_Count) && is_nn_int(data$Adverse_Events) && is_nn_int(data$Hospitalisations))
    
    checks$time_valid <- isTRUE(is.numeric(data$Followup_Days) && all(data$Followup_Days > 0) && is.numeric(data$Treatment_Duration) && all(data$Treatment_Duration > 0))
    
    checks$hosp_consistent <- isTRUE(all((data$Hospitalised == 1) == (data$Hospitalisations > 0)))
    
    errs <- c(unique_id = "Patient_ID invalid.", age_valid = "Age invalid.", bmi_valid = "BMI invalid.", bp_valid = "BP invalid.",
              categorical_valid = "Categorical invalid.", binary_valid = "Binary invalid.", counts_valid = "Counts invalid.",
              time_valid = "Time invalid.", hosp_consistent = "Hospitalised indicator inconsistent.")
    for (chk in names(errs)) if (!checks[[chk]]) messages <- c(messages, errs[[chk]])
  }
  
  valid <- all(unlist(checks))
  cat("Validation Summary: Valid =", valid, "| Passed checks =", sum(unlist(checks)), "/", length(checks), "\n")
  if (!valid) cat("Errors:\n", paste("-", messages, collapse = "\n"), "\n")
  
  list(valid = valid, checks = checks, messages = messages)
}
