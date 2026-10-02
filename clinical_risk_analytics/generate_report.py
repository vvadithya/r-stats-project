#!/usr/bin/env python3
"""
Generate the final academic report (PDF) for the Clinical Risk Analytics project.
This script reads the output files and figures and compiles them into a formatted PDF.
"""
import os
import csv
from fpdf import FPDF

BASE = os.path.dirname(os.path.abspath(__file__))
DATA_DIR = os.path.join(BASE, "data")
OUTPUT_DIR = os.path.join(BASE, "output")
TABLES_DIR = os.path.join(OUTPUT_DIR, "tables")
FIGURES_DIR = os.path.join(OUTPUT_DIR, "figures")
REPORT_DIR = os.path.join(BASE, "report")
os.makedirs(REPORT_DIR, exist_ok=True)

# ---------------------------------------------------------------------------
# Helper: read text file
# ---------------------------------------------------------------------------
def read_text(path):
    with open(path, "r") as f:
        return f.read()

def read_csv_rows(path):
    with open(path, "r") as f:
        return list(csv.reader(f))

# ---------------------------------------------------------------------------
# PDF setup
# ---------------------------------------------------------------------------
class ReportPDF(FPDF):
    def header(self):
        if self.page_no() > 1:
            self.set_font("Helvetica", "I", 8)
            self.cell(0, 5, "Clinical Risk Analytics - Simulated Patient Cohort", align="C")
            self.ln(8)

    def footer(self):
        self.set_y(-15)
        self.set_font("Helvetica", "I", 8)
        self.cell(0, 10, f"Page {self.page_no()}/{{nb}}  |  All data is SIMULATED - not for clinical use", align="C")

    def section_title(self, title, level=1):
        sizes = {1: 16, 2: 13, 3: 11}
        self.set_font("Helvetica", "B", sizes.get(level, 11))
        self.ln(4)
        self.cell(0, 8, title)
        self.ln(10)

    def body_text(self, text):
        self.set_font("Helvetica", "", 10)
        self.multi_cell(0, 5, text)
        self.ln(2)

    def add_table(self, headers, rows, col_widths=None):
        if col_widths is None:
            n = len(headers)
            col_widths = [self.epw / n] * n
        self.set_font("Helvetica", "B", 8)
        for i, h in enumerate(headers):
            self.cell(col_widths[i], 6, h, border=1, align="C")
        self.ln()
        self.set_font("Helvetica", "", 8)
        for row in rows:
            for i, val in enumerate(row):
                self.cell(col_widths[i], 5, str(val)[:30], border=1, align="C")
            self.ln()
        self.ln(3)

    def add_figure(self, path, caption, w=170):
        if os.path.exists(path):
            self.image(path, x=(210 - w) / 2, w=w)
            self.ln(3)
            self.set_font("Helvetica", "I", 9)
            self.cell(0, 5, caption, align="C")
            self.ln(8)

pdf = ReportPDF()
pdf.alias_nb_pages()
pdf.set_auto_page_break(auto=True, margin=20)

# ---------------------------------------------------------------------------
# TITLE PAGE
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.ln(40)
pdf.set_font("Helvetica", "B", 24)
pdf.cell(0, 12, "Clinical Risk Analytics", align="C")
pdf.ln(14)
pdf.set_font("Helvetica", "", 16)
pdf.cell(0, 10, "in a Simulated Patient Cohort", align="C")
pdf.ln(16)
pdf.set_font("Helvetica", "I", 12)
pdf.cell(0, 8, "An R-Based Biostatistical Analysis Pipeline", align="C")
pdf.ln(20)
pdf.set_font("Helvetica", "", 11)
pdf.cell(0, 7, "Academic R Programming / Biostatistics Project", align="C")
pdf.ln(8)
pdf.cell(0, 7, "Implementation Language: R  |  Design Document: CRA-SDD-001", align="C")
pdf.ln(8)
pdf.cell(0, 7, "Data Type: Fully synthetic / simulated patient data", align="C")
pdf.ln(20)

pdf.set_draw_color(200, 0, 0)
pdf.set_line_width(0.5)
pdf.rect(25, pdf.get_y(), 160, 20)
pdf.set_font("Helvetica", "B", 10)
pdf.set_text_color(200, 0, 0)
pdf.cell(0, 10, "DISCLAIMER: All patient data in this report is fully synthetic.", align="C")
pdf.ln(7)
pdf.cell(0, 10, "No real patient information is used. Findings are for educational purposes only.", align="C")
pdf.set_text_color(0, 0, 0)

# ---------------------------------------------------------------------------
# TABLE OF CONTENTS
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("Table of Contents")
toc = [
    "1. Introduction",
    "2. Methodology",
    "3. Descriptive Statistics",
    "4. Hypothesis Testing Results",
    "5. Regression Model Results",
    "6. Survival Analysis",
    "7. Risk Scoring",
    "8. Figures",
    "9. Interpretation and Discussion",
    "10. Limitations",
    "11. Conclusion",
]
pdf.set_font("Helvetica", "", 11)
for item in toc:
    pdf.cell(0, 7, item)
    pdf.ln(7)

# ---------------------------------------------------------------------------
# 1. INTRODUCTION
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("1. Introduction")
pdf.body_text(
    "This report presents the results of a biostatistical analysis pipeline applied to a "
    "simulated cohort of 1,000 patients. The project was implemented entirely in R, following "
    "the specifications of Software Design Document CRA-SDD-001. The pipeline demonstrates "
    "core biostatistical methods including descriptive statistics, hypothesis testing, regression "
    "modelling (linear, logistic, and Poisson), Kaplan-Meier survival analysis, and rule-based "
    "clinical risk scoring."
)
pdf.body_text(
    "The primary goal is to exercise and demonstrate statistical methods from the course syllabus "
    "using a realistic but entirely synthetic clinical dataset. All patient records are generated "
    "programmatically using controlled probability distributions. No real patient information is "
    "used anywhere in this project."
)
pdf.section_title("1.1 Research Questions", level=2)
pdf.body_text(
    "The analysis addresses the following questions:\n"
    "  1. Do mean biomarker values differ between treatment groups?\n"
    "  2. Do mean biomarker values differ across disease severity categories?\n"
    "  3. How strongly are continuous clinical variables associated?\n"
    "  4. What factors predict hospitalisation probability?\n"
    "  5. What factors predict adverse event frequency?\n"
    "  6. Do survival outcomes differ across risk groups?\n"
    "  7. Can a transparent rule-based risk score stratify patients meaningfully?"
)

# ---------------------------------------------------------------------------
# 2. METHODOLOGY
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("2. Methodology")
pdf.section_title("2.1 Data Generation", level=2)
pdf.body_text(
    "A synthetic cohort of 1,000 patients was generated using set.seed(2026) for full "
    "reproducibility. Continuous variables (Age, BMI, Blood Pressure, Biomarkers) were drawn "
    "from normal distributions with clinically plausible parameters. Categorical variables "
    "(Sex, Smoking Status, Treatment, Disease Severity) were sampled from multinomial "
    "distributions. Binary outcomes (Treatment Response, Hospitalisation, Death) were generated "
    "from Bernoulli processes with probabilities dependent on patient characteristics. Count "
    "outcomes (Adverse Events, Hospitalisations) were generated using Poisson distributions."
)
pdf.section_title("2.2 Statistical Methods", level=2)
pdf.body_text(
    "The following methods were applied:\n"
    "  - Descriptive statistics (means, medians, SDs, frequencies)\n"
    "  - Two-sample Welch t-test (Biomarker A by Treatment)\n"
    "  - One-way ANOVA (Biomarker A by Disease Severity)\n"
    "  - Pearson correlation and covariance matrices\n"
    "  - Simple linear regression (Biomarker_A ~ Age)\n"
    "  - Multiple linear regression (Biomarker_A ~ Age + BMI + Treatment + Severity)\n"
    "  - Binary logistic regression (Hospitalised ~ multiple predictors)\n"
    "  - Poisson regression (Adverse_Events ~ multiple predictors)\n"
    "  - Kaplan-Meier survival analysis with log-rank test\n"
    "  - Rule-based composite risk scoring"
)
pdf.section_title("2.3 Software Environment", level=2)
pdf.body_text(
    "Implementation language: R (version 4.x). All analyses use base R except for survival "
    "analysis which uses the 'survival' package. The project consists of 9 modular R source "
    "files totalling approximately 500 executable lines of code."
)

# ---------------------------------------------------------------------------
# 3. DESCRIPTIVE STATISTICS
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("3. Descriptive Statistics")
pdf.body_text(
    "Table 1 presents the summary statistics for the continuous clinical variables in the "
    "simulated cohort."
)

# Read descriptive summary CSV
desc_rows = read_csv_rows(os.path.join(TABLES_DIR, "descriptive_summary.csv"))
if desc_rows:
    headers = desc_rows[0]
    data_r = desc_rows[1:]
    cw = [30, 15, 20, 20, 20, 20, 20]
    # Truncate values for display
    clean_rows = []
    for row in data_r:
        clean = []
        for i, v in enumerate(row):
            try:
                if i > 0:
                    clean.append(str(round(float(v), 2)))
                else:
                    clean.append(v)
            except:
                clean.append(v)
        clean_rows.append(clean)
    pdf.add_table(headers, clean_rows, cw)

pdf.set_font("Helvetica", "I", 9)
pdf.cell(0, 5, "Table 1: Descriptive statistics of continuous clinical variables (N = 1,000 simulated patients).", align="C")
pdf.ln(10)

pdf.body_text(
    "The cohort has a mean age of approximately 55 years (SD 14.7), mean BMI of 27.0 (SD 4.7), "
    "and mean systolic blood pressure of 130 mmHg (SD 16.5). Biomarker A has a mean of 50.7 "
    "(SD 12.0) and Biomarker B a mean of 30.2 (SD 8.8). Mean follow-up duration is 574 days "
    "(SD 308), and mean treatment duration is 181 days (SD 61)."
)

# Read risk summary
pdf.section_title("3.1 Risk Group Distribution", level=2)
risk_rows = read_csv_rows(os.path.join(TABLES_DIR, "risk_summary.csv"))
if risk_rows:
    headers_r = risk_rows[0]
    data_rr = []
    for row in risk_rows[1:]:
        clean = []
        for i, v in enumerate(row):
            try:
                if i >= 2:
                    clean.append(str(round(float(v), 2)))
                else:
                    clean.append(v)
            except:
                clean.append(v)
        data_rr.append(clean)
    ncols = len(headers_r)
    cw2 = [pdf.epw / ncols] * ncols
    pdf.add_table(headers_r, data_rr, cw2)

pdf.set_font("Helvetica", "I", 9)
pdf.cell(0, 5, "Table 2: Patient distribution and outcomes by risk group.", align="C")
pdf.ln(8)

pdf.body_text(
    "The risk scoring system classified 41.3% of patients as Low Risk, 43.0% as Moderate Risk, "
    "and 15.7% as High Risk. As expected, hospitalisation and death rates increase substantially "
    "across risk groups, confirming the discriminative capacity of the scoring system."
)

# ---------------------------------------------------------------------------
# 4. HYPOTHESIS TESTING
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("4. Hypothesis Testing Results")

stat_text = read_text(os.path.join(OUTPUT_DIR, "statistical_tests.txt"))

pdf.section_title("4.1 Two-Sample T-Test", level=2)
pdf.body_text(
    "Research Question: Do mean Biomarker A values differ between treatment groups?\n\n"
    "A Welch two-sample t-test was performed comparing Biomarker A between Treatment A and "
    "Treatment B. The test yielded t = -5.87, df = 990.5, p < 0.001. The mean Biomarker A "
    "was 48.5 in Treatment A and 52.8 in Treatment B, with a 95% CI for the difference of "
    "[-5.83, -2.91]. This indicates a statistically significant difference in biomarker levels "
    "between treatment groups, consistent with the simulation design where Treatment B was "
    "specified to produce higher Biomarker A values."
)

pdf.section_title("4.2 One-Way ANOVA", level=2)
pdf.body_text(
    "Research Question: Do mean Biomarker A values differ across disease severity categories?\n\n"
    "A one-way ANOVA comparing Biomarker A across Mild, Moderate, and Severe disease groups "
    "yielded F(2, 997) = 120.1, p < 0.001. This highly significant result indicates that "
    "biomarker levels differ across severity groups. This is consistent with the simulation "
    "design where Severe patients were generated with higher Biomarker A means (+10 units) "
    "and Mild patients with lower means (-5 units)."
)

pdf.section_title("4.3 Correlation Analysis", level=2)
pdf.body_text(
    "Pearson correlations were computed among the continuous clinical variables. Notable "
    "associations include:\n"
    "  - Age and Blood Pressure: r = 0.41 (moderate positive)\n"
    "  - Age and Comorbidity Count: r = 0.46 (moderate positive)\n"
    "  - Biomarker A and Biomarker B: r = 0.44 (moderate positive)\n\n"
    "These correlations align with the simulation design: blood pressure and comorbidity "
    "counts were intentionally influenced by age, and Biomarker B was generated with a "
    "weak-to-moderate dependence on Biomarker A."
)

# ---------------------------------------------------------------------------
# 5. REGRESSION MODELS
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("5. Regression Model Results")

pdf.section_title("5.1 Simple Linear Regression", level=2)
pdf.body_text(
    "Model: Biomarker_A ~ Age\n\n"
    "Age alone is not a significant predictor of Biomarker A (beta = -0.011, p = 0.673, "
    "R-squared < 0.001). This reflects the simulation design where disease severity and "
    "treatment group, rather than age, drive biomarker variation."
)

pdf.section_title("5.2 Multiple Linear Regression", level=2)
pdf.body_text(
    "Model: Biomarker_A ~ Age + BMI + Treatment + Disease_Severity\n\n"
    "The multiple regression model explains 23.4% of the variance in Biomarker A (R-squared "
    "= 0.234). Treatment B is associated with +4.70 units higher Biomarker A (p < 0.001). "
    "Disease Severity has a strong linear effect (+10.27 per severity level, p < 0.001). Age "
    "and BMI are not significant predictors. These results correctly recover the relationships "
    "embedded in the data generation process."
)

pdf.section_title("5.3 Logistic Regression", level=2)
pdf.body_text(
    "Model: Hospitalised ~ Age + BMI + Disease_Severity + Comorbidity_Count + Biomarker_A + Treatment\n\n"
    "Disease Severity (OR linear component: exp(1.14) = 3.13, p < 0.001) and Comorbidity Count "
    "(OR per unit: exp(0.31) = 1.36, p < 0.001) are the strongest predictors of hospitalisation. "
    "Age, BMI, Biomarker A, and Treatment are not significant predictors in this model. The AIC "
    "is 838.65, with null deviance 918.09 reduced to residual deviance 822.65."
)

pdf.section_title("5.4 Poisson Regression", level=2)
pdf.body_text(
    "Model: Adverse_Events ~ Age + Treatment + Disease_Severity + Comorbidity_Count\n\n"
    "Age (beta = 0.036, p < 0.001), Disease Severity (p < 0.01), and Comorbidity Count "
    "(beta = 0.16, p < 0.001) are significant predictors of adverse event counts. Treatment "
    "group is not significant (p = 0.506). The model AIC is 1293.6, with null deviance 945.1 "
    "reduced to 752.0, indicating a substantial improvement in fit."
)

# ---------------------------------------------------------------------------
# 6. SURVIVAL ANALYSIS
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("6. Survival Analysis")
pdf.body_text(
    "Kaplan-Meier survival curves were estimated for the three risk groups (Low, Moderate, High) "
    "using follow-up time and death as the time-to-event outcome. A total of 121 death events "
    "were observed across 1,000 patients during the follow-up period."
)
pdf.body_text(
    "The log-rank test yielded chi-squared = 49.62 (df = 2, p < 0.001), indicating statistically "
    "significant differences in survival across risk groups. Median survival was only estimable "
    "for the High Risk group (973 days), while Low and Moderate Risk groups did not reach median "
    "survival during follow-up, reflecting their lower event rates."
)
pdf.add_figure(
    os.path.join(FIGURES_DIR, "fig_06_survival_curve.png"),
    "Figure 6: Kaplan-Meier survival curves by risk group.",
    w=150
)

# ---------------------------------------------------------------------------
# 7. RISK SCORING
# ---------------------------------------------------------------------------
pdf.section_title("7. Risk Scoring")
pdf.body_text(
    "A transparent, rule-based risk score was constructed from the following clinical criteria:\n\n"
    "  - Age > 60: +1 point\n"
    "  - BMI > 30: +1 point\n"
    "  - Disease Severity = Severe: +2 points\n"
    "  - Biomarker A > cohort median: +2 points\n"
    "  - Comorbidity Count >= 3: +2 points\n"
    "  - Current Smoker: +1 point\n"
    "  - Previously Hospitalised: +2 points\n\n"
    "Classification: 0-2 = Low Risk, 3-5 = Moderate Risk, 6+ = High Risk.\n\n"
    "This scoring system is a software demonstration device and is not a clinically validated "
    "instrument. However, it successfully stratifies simulated patients into groups with "
    "meaningfully different hospitalisation and mortality rates, as shown in Table 2."
)

# ---------------------------------------------------------------------------
# 8. FIGURES
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("8. Figures")

figures = [
    ("fig_01_age_distribution.png", "Figure 1: Distribution of patient age in the simulated cohort."),
    ("fig_02_biomarker_treatment.png", "Figure 2: Biomarker A values by treatment group."),
    ("fig_03_severity_boxplot.png", "Figure 3: Biomarker A values by disease severity."),
    ("fig_04_correlation_matrix.png", "Figure 4: Correlation matrix of continuous clinical variables."),
    ("fig_05_hospitalization.png", "Figure 5: Hospitalisation rate by risk group."),
    ("fig_07_age_biomarker_scatter.png", "Figure 7: Age vs Biomarker A scatter plot coloured by treatment."),
]

for fname, caption in figures:
    fpath = os.path.join(FIGURES_DIR, fname)
    if pdf.get_y() > 170:
        pdf.add_page()
    pdf.add_figure(fpath, caption, w=150)

# ---------------------------------------------------------------------------
# 9. INTERPRETATION AND DISCUSSION
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("9. Interpretation and Discussion")
pdf.body_text(
    "The simulated analysis pipeline successfully demonstrates a range of biostatistical "
    "methods using a coherent synthetic dataset. Key observations include:"
)
pdf.body_text(
    "1. Treatment effects: The t-test and multiple regression consistently detected the "
    "designed difference in Biomarker A between treatment groups, confirming that the "
    "statistical methods correctly identify known relationships in controlled data."
)
pdf.body_text(
    "2. Disease severity: ANOVA and regression results show that disease severity is the "
    "strongest driver of biomarker variation, hospitalisation, and adverse events. This "
    "aligns with the simulation parameters where severity was given the largest effect sizes."
)
pdf.body_text(
    "3. Comorbidity burden: Higher comorbidity counts predicted increased hospitalisation "
    "(logistic regression) and adverse events (Poisson regression), demonstrating the "
    "ability of count-based and binary outcome models to detect risk factors."
)
pdf.body_text(
    "4. Survival differences: The Kaplan-Meier analysis and log-rank test confirmed "
    "significant survival differences across risk groups. High-risk patients showed "
    "notably poorer survival compared to low- and moderate-risk patients."
)
pdf.body_text(
    "5. Risk stratification: The rule-based risk score, though not clinically validated, "
    "produced intuitive and internally consistent patient groupings. Hospitalisation rates "
    "ranged from 3.6% (Low Risk) to 59.2% (High Risk), and death rates from 5.3% to 30.6%."
)

# ---------------------------------------------------------------------------
# 10. LIMITATIONS
# ---------------------------------------------------------------------------
pdf.add_page()
pdf.section_title("10. Limitations")
pdf.body_text(
    "1. Synthetic data: All data is simulated. The results cannot establish real-world causal "
    "relationships or estimate true clinical parameters. Effect sizes and outcome rates depend "
    "entirely on the chosen simulation parameters."
)
pdf.body_text(
    "2. Risk score: The composite risk score is a software demonstration device and has not "
    "undergone clinical validation. It should not be used for patient-level decisions."
)
pdf.body_text(
    "3. Model assumptions: Model assumptions (linearity, normality of residuals, proportional "
    "hazards) were checked at a basic academic level. This is not a full statistical validation study."
)
pdf.body_text(
    "4. Treatment assignment: The simulated treatment assignment is not equivalent to "
    "randomised clinical trial evidence. Causal interpretation of treatment effects is not warranted."
)
pdf.body_text(
    "5. Scope: The project prioritises syllabus coverage and reproducibility over real-world "
    "clinical realism. Survival analysis is included as an educational demonstration."
)

# ---------------------------------------------------------------------------
# 11. CONCLUSION
# ---------------------------------------------------------------------------
pdf.section_title("11. Conclusion")
pdf.body_text(
    "This project demonstrates a complete, reproducible biostatistical analysis pipeline "
    "in R. Starting from synthetic data generation, the pipeline progresses through data "
    "validation, descriptive analysis, hypothesis testing, regression modelling, survival "
    "analysis, and risk scoring. All methods are traceable to defined research questions "
    "and course syllabus topics."
)
pdf.body_text(
    "The modular design (9 R source files, ~500 executable lines) supports maintainability "
    "and reproducibility. The use of set.seed(2026) ensures that the entire pipeline can be "
    "re-executed with identical results. All outputs, including 7 publication-quality figures "
    "and comprehensive statistical summaries, are generated automatically."
)
pdf.body_text(
    "All patient data and clinical findings reported herein are simulated and do not represent "
    "real populations or clinical evidence."
)

# ---------------------------------------------------------------------------
# Save PDF
# ---------------------------------------------------------------------------
output_path = os.path.join(REPORT_DIR, "final_report.pdf")
pdf.output(output_path)
print(f"Report saved to: {output_path}")
