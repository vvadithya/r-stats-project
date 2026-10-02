# Clinical Risk Analytics - Visualization functions
# Base R graphics only

#' Setup common base R plot defaults
#' @return A list of original par values (invisible) for restore
setup_plot_defaults <- function() {
  old_par <- par(mar = c(5, 5, 4, 2) + 0.1,
                 cex.axis = 1.2,
                 cex.lab = 1.3,
                 cex.main = 1.5,
                 bty = "l",
                 las = 1)
  invisible(old_par)
}

#' Create and save all clinical plots (excluding survival, handled separately)
#' @param data Data frame containing clinical data (with Risk_Group already added)
#' @param output_dir Directory to save output PNG files
save_clinical_plots <- function(data, output_dir) {
  if (!dir.exists(output_dir)) dir.create(output_dir, recursive = TRUE)

  # Fig 01: Age Distribution (histogram)
  png(file.path(output_dir, "fig_01_age_distribution.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  hist(data$Age, main = "Distribution of Patient Age", xlab = "Age (years)",
       ylab = "Frequency", col = "steelblue", border = "white", breaks = 15)
  abline(v = mean(data$Age, na.rm = TRUE), col = "red", lwd = 2, lty = 2)
  legend("topright", legend = paste("Mean =", round(mean(data$Age), 1)),
         col = "red", lty = 2, lwd = 2, bty = "n")
  par(op); dev.off()

  # Fig 02: Biomarker A by Treatment (boxplot)
  png(file.path(output_dir, "fig_02_biomarker_treatment.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  boxplot(Biomarker_A ~ Treatment, data = data, main = "Biomarker A by Treatment Group",
          xlab = "Treatment Group", ylab = "Biomarker A", col = c("lightcoral", "lightblue"))
  par(op); dev.off()

  # Fig 03: Biomarker A by Disease Severity (boxplot)
  png(file.path(output_dir, "fig_03_severity_boxplot.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  boxplot(Biomarker_A ~ Disease_Severity, data = data,
          main = "Biomarker A by Disease Severity",
          xlab = "Disease Severity", ylab = "Biomarker A",
          col = c("lightgreen", "gold", "salmon"))
  par(op); dev.off()

  # Fig 04: Correlation Matrix (heatmap)
  png(file.path(output_dir, "fig_04_correlation_matrix.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  vars <- c("Age", "BMI", "Blood_Pressure", "Biomarker_A", "Biomarker_B")
  cor_mat <- cor(data[, vars], use = "complete.obs")
  colors <- colorRampPalette(c("blue", "white", "red"))(20)
  nv <- length(vars)
  image(1:nv, 1:nv, cor_mat[, nv:1], axes = FALSE, xlab = "", ylab = "",
        main = "Correlation Matrix of Clinical Variables", col = colors)
  axis(1, 1:nv, vars, las = 2, cex.axis = 0.9)
  axis(2, 1:nv, rev(vars), las = 2, cex.axis = 0.9)
  for (i in 1:nv) for (j in 1:nv) {
    text(i, nv + 1 - j, round(cor_mat[i, j], 2), cex = 1.1,
         col = ifelse(abs(cor_mat[i, j]) > 0.5, "white", "black"))
  }
  box()
  par(op); dev.off()

  # Fig 05: Hospitalization Rate by Risk Group (barplot)
  png(file.path(output_dir, "fig_05_hospitalization.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  hosp_rates <- tapply(data$Hospitalised, data$Risk_Group, mean, na.rm = TRUE)
  barplot(hosp_rates, main = "Hospitalization Rate by Risk Group",
          ylab = "Hospitalization Rate", col = c("lightgreen", "gold", "salmon"),
          ylim = c(0, min(1, max(hosp_rates, na.rm = TRUE) * 1.2)))
  par(op); dev.off()

  # Fig 07: Scatter plot Age vs Biomarker A coloured by Treatment
  png(file.path(output_dir, "fig_07_age_biomarker_scatter.png"), width = 800, height = 600)
  op <- setup_plot_defaults()
  trt_levels <- levels(factor(data$Treatment))
  trt_cols <- c("lightcoral", "lightblue")
  plot(data$Age, data$Biomarker_A, main = "Age vs Biomarker A by Treatment",
       xlab = "Age (years)", ylab = "Biomarker A", pch = 16, cex = 0.8,
       col = ifelse(data$Treatment == trt_levels[1], trt_cols[1], trt_cols[2]))
  legend("topright", legend = trt_levels, col = trt_cols, pch = 16, bty = "n")
  par(op); dev.off()

  cat("  Saved figures 01-05 and 07 to", output_dir, "\n")
}
