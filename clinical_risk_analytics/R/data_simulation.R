# Helper function for generating binary outcomes
simulate_binary <- function(n, p) {
  rbinom(n, size = 1, prob = p)
}

# Main function to generate synthetic patient data
generate_patients <- function(n = 1000) {
  # Patient ID
  Patient_ID <- seq_len(n)
  
  # Demographics
  Age <- round(pmin(pmax(rnorm(n, mean = 55, sd = 15), 18), 90))
  Sex <- factor(sample(c("Male", "Female"), n, replace = TRUE, prob = c(0.5, 0.5)))
  BMI <- round(pmin(pmax(rnorm(n, mean = 27, sd = 5), 15), 50), 1)
  
  # Clinical history
  Smoking_Status <- factor(
    sample(c("Never", "Former", "Current"), n, replace = TRUE, prob = c(0.45, 0.35, 0.20)),
    levels = c("Never", "Former", "Current")
  )
  Disease_Severity <- ordered(
    sample(c("Mild", "Moderate", "Severe"), n, replace = TRUE, prob = c(0.4, 0.4, 0.2)),
    levels = c("Mild", "Moderate", "Severe")
  )
  # Constrain lambda to be strictly positive
  Comorbidity_Count <- rpois(n, lambda = pmax(0.1, 2 + (Age - 55) * 0.05))
  
  # Baseline clinical measures
  Blood_Pressure <- round(pmin(pmax(130 + (Age - 55) * 0.5 + rnorm(n, 0, 15), 80), 220))
  
  # Treatment assignment
  Treatment <- factor(sample(c("Treatment_A", "Treatment_B"), n, replace = TRUE))
  
  # Biomarkers (influenced by severity and treatment)
  biomarker_a_mean <- 50 + 
    ifelse(Disease_Severity == "Mild", -5, ifelse(Disease_Severity == "Moderate", 0, 10)) + 
    ifelse(Treatment == "Treatment_A", -3, 3)
  Biomarker_A <- round(rnorm(n, mean = biomarker_a_mean, sd = 10), 1)
  # Weak correlation with Biomarker A
  Biomarker_B <- round(30 + (Biomarker_A - 50) * 0.3 + rnorm(n, 0, 8), 1)
  
  # Treatment course and outcomes
  Treatment_Duration <- round(pmax(1, rnorm(n, mean = 180, sd = 60)))
  
  # Calculate treatment response probability based on group and severity
  prob_response <- plogis(-0.5 + 
                          ifelse(Treatment == "Treatment_A", 0.5, -0.5) - 
                          ifelse(Disease_Severity == "Severe", 1, 0))
  Treatment_Response <- simulate_binary(n, p = prob_response)
  
  # Adverse events count (Poisson)
  ae_lambda <- exp(-2 + (Age - 55) * 0.02 + 
                   ifelse(Treatment == "Treatment_B", 0.2, 0) + 
                   ifelse(Disease_Severity == "Severe", 0.5, 0) + 
                   Comorbidity_Count * 0.2)
  Adverse_Events <- rpois(n, lambda = ae_lambda)
  
  # Hospitalisations count (Poisson)
  hosp_lambda <- exp(-3 + 
                     ifelse(Disease_Severity == "Severe", 1.5, ifelse(Disease_Severity == "Moderate", 0.5, 0)) + 
                     Comorbidity_Count * 0.3)
  Hospitalisations <- rpois(n, lambda = hosp_lambda)
  Hospitalised <- ifelse(Hospitalisations > 0, 1, 0)
  
  # Follow-up and survival
  Followup_Days <- round(runif(n, min = 30, max = 1095))
  
  # Death probability (~15-20% overall event rate targeted)
  prob_death <- plogis(-3.5 + (Age - 55) * 0.05 + 
                       ifelse(Disease_Severity == "Severe", 1.5, ifelse(Disease_Severity == "Moderate", 0.5, 0)) + 
                       Comorbidity_Count * 0.3)
  Death <- simulate_binary(n, p = prob_death)
  
  # Assemble into data frame
  data.frame(
    Patient_ID, Age, Sex, BMI, Smoking_Status, Disease_Severity, 
    Comorbidity_Count, Blood_Pressure, Treatment, Biomarker_A, 
    Biomarker_B, Treatment_Duration, Treatment_Response, 
    Adverse_Events, Hospitalisations, Hospitalised, 
    Followup_Days, Death,
    stringsAsFactors = FALSE
  )
}
