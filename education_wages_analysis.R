# ==============================================================================
# Education, Knowledge of World Work (KWW), and Wages Analysis
# Using Wooldridge wage2 dataset
# ==============================================================================
# Research Question: Do workers with higher years of education earn higher wages
# than those with less education, even after accounting for KWW scores?
#
# Data Source: M. Blackburn and D. Neumark (1992),
# "Unobserved Ability, Efficiency Wages, and Interindustry Wage Differentials"
# ==============================================================================

# Load required packages
library(wooldridge)  # For wage2 dataset
library(ggplot2)     # For visualizations
library(dplyr)       # For data manipulation
library(gridExtra)   # For arranging multiple plots
library(stargazer)   # For regression tables
library(car)         # For VIF and additional diagnostics

# Load the wage2 dataset
data("wage2")

# ==============================================================================
# 1. EXPLORATORY DATA ANALYSIS
# ==============================================================================

# Display dataset structure
cat("\n=== DATASET STRUCTURE ===\n")
str(wage2)

# Summary statistics
cat("\n=== SUMMARY STATISTICS ===\n")
summary(wage2[, c("wage", "educ", "KWW")])

# Check for missing values
cat("\n=== MISSING VALUES ===\n")
colSums(is.na(wage2[, c("wage", "educ", "KWW")]))

# Create a clean dataset
wage_data <- wage2 %>%
  select(wage, educ, KWW, IQ, exper, tenure, age, married, black, south, urban, meduc, feduc) %>%
  na.omit()

cat(sprintf("\nSample size after removing missing values: %d observations\n", nrow(wage_data)))

# Descriptive statistics by education level
cat("\n=== DESCRIPTIVE STATISTICS BY EDUCATION LEVEL ===\n")
wage_data %>%
  mutate(educ_group = cut(educ,
                          breaks = c(0, 12, 14, 16, 20),
                          labels = c("HS or less", "Some College", "College Grad", "Post-Grad"))) %>%
  group_by(educ_group) %>%
  summarise(
    n = n(),
    mean_wage = mean(wage),
    sd_wage = sd(wage),
    mean_kww = mean(KWW),
    sd_kww = sd(KWW),
    mean_educ = mean(educ)
  ) %>%
  print()

# ==============================================================================
# 2. CORRELATION ANALYSIS
# ==============================================================================

cat("\n=== CORRELATION MATRIX ===\n")
cor_matrix <- cor(wage_data[, c("wage", "educ", "KWW", "IQ")])
print(round(cor_matrix, 3))

# ==============================================================================
# 3. REGRESSION ANALYSIS
# ==============================================================================

cat("\n=== REGRESSION MODELS ===\n\n")

# Model 1: Simple regression of wage on education
model1 <- lm(wage ~ educ, data = wage_data)

cat("MODEL 1: Wage = β0 + β1*Education\n")
cat("(Tests the unconditional effect of education on wages)\n\n")
summary(model1)

# Model 2: Wage on education, controlling for KWW
model2 <- lm(wage ~ educ + KWW, data = wage_data)

cat("\n\nMODEL 2: Wage = β0 + β1*Education + β2*KWW\n")
cat("(Tests the effect of education after controlling for KWW)\n\n")
summary(model2)

# Model 3: Wage on KWW only (for comparison)
model3 <- lm(wage ~ KWW, data = wage_data)

cat("\n\nMODEL 3: Wage = β0 + β1*KWW\n")
cat("(Tests the unconditional effect of KWW on wages)\n\n")
summary(model3)

# Model 4: Full model with additional controls
model4 <- lm(wage ~ educ + KWW + exper + tenure + married + black + south + urban,
             data = wage_data)

cat("\n\nMODEL 4: Wage = β0 + β1*Education + β2*KWW + Controls\n")
cat("(Tests the effect of education with KWW and demographic controls)\n\n")
summary(model4)

# ==============================================================================
# 4. HYPOTHESIS TESTING
# ==============================================================================

cat("\n\n=== KEY FINDINGS ===\n\n")

# Extract coefficients
coef1_educ <- summary(model1)$coefficients["educ", c("Estimate", "Std. Error", "Pr(>|t|)")]
coef2_educ <- summary(model2)$coefficients["educ", c("Estimate", "Std. Error", "Pr(>|t|)")]
coef2_kww <- summary(model2)$coefficients["KWW", c("Estimate", "Std. Error", "Pr(>|t|)")]

cat(sprintf("1. Education effect WITHOUT controlling for KWW:\n"))
cat(sprintf("   Coefficient: %.3f (SE: %.3f, p-value: %.4f)\n",
            coef1_educ[1], coef1_educ[2], coef1_educ[3]))
cat(sprintf("   Interpretation: Each additional year of education is associated with\n"))
cat(sprintf("   a $%.2f increase in monthly wage\n\n", coef1_educ[1]))

cat(sprintf("2. Education effect AFTER controlling for KWW:\n"))
cat(sprintf("   Coefficient: %.3f (SE: %.3f, p-value: %.4f)\n",
            coef2_educ[1], coef2_educ[2], coef2_educ[3]))
cat(sprintf("   Interpretation: Holding KWW constant, each additional year of education\n"))
cat(sprintf("   is associated with a $%.2f change in monthly wage\n\n", coef2_educ[1]))

cat(sprintf("3. KWW effect (controlling for education):\n"))
cat(sprintf("   Coefficient: %.3f (SE: %.3f, p-value: %.4f)\n",
            coef2_kww[1], coef2_kww[2], coef2_kww[3]))
cat(sprintf("   Interpretation: Holding education constant, each 1-point increase in KWW\n"))
cat(sprintf("   is associated with a $%.2f increase in monthly wage\n\n", coef2_kww[1]))

# Calculate percentage change in education coefficient
pct_change <- ((coef2_educ[1] - coef1_educ[1]) / coef1_educ[1]) * 100

cat(sprintf("4. Change in education coefficient after adding KWW:\n"))
cat(sprintf("   The education coefficient changed by %.1f%%\n", pct_change))
if (abs(pct_change) > 30) {
  cat("   This represents a SUBSTANTIAL change, suggesting KWW explains\n")
  cat("   a large portion of the education-wage relationship.\n\n")
} else {
  cat("   This represents a moderate change.\n\n")
}

# R-squared comparison
r2_model1 <- summary(model1)$r.squared
r2_model2 <- summary(model2)$r.squared
r2_model3 <- summary(model3)$r.squared

cat(sprintf("5. Model fit comparison (R-squared):\n"))
cat(sprintf("   Model 1 (Education only): %.4f\n", r2_model1))
cat(sprintf("   Model 2 (Education + KWW): %.4f\n", r2_model2))
cat(sprintf("   Model 3 (KWW only): %.4f\n\n", r2_model3))

# Check multicollinearity
cat("6. Multicollinearity check (VIF for Model 2):\n")
vif_values <- vif(model2)
print(vif_values)
cat("\n   Note: VIF < 5 indicates low multicollinearity\n\n")

# ==============================================================================
# 5. VISUALIZATIONS
# ==============================================================================

cat("\nGenerating visualizations...\n")

# Create output directory for plots
if (!dir.exists("plots")) {
  dir.create("plots")
}

# Plot 1: Scatterplot of Wage vs Education (unconditional)
p1 <- ggplot(wage_data, aes(x = educ, y = wage)) +
  geom_point(alpha = 0.4, color = "steelblue") +
  geom_smooth(method = "lm", se = TRUE, color = "darkred", linewidth = 1.2) +
  labs(title = "Wage vs. Education (Unconditional Relationship)",
       subtitle = sprintf("Slope = %.2f, R² = %.3f", coef(model1)[2], r2_model1),
       x = "Years of Education",
       y = "Monthly Wage ($)") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11))

# Plot 2: Scatterplot of Wage vs KWW
p2 <- ggplot(wage_data, aes(x = KWW, y = wage)) +
  geom_point(alpha = 0.4, color = "darkgreen") +
  geom_smooth(method = "lm", se = TRUE, color = "darkred", linewidth = 1.2) +
  labs(title = "Wage vs. Knowledge of World Work (KWW)",
       subtitle = sprintf("Slope = %.2f, R² = %.3f", coef(model3)[2], r2_model3),
       x = "KWW Score",
       y = "Monthly Wage ($)") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11))

# Plot 3: Partial regression plot - Education effect after controlling for KWW
# Create residuals
kww_resid <- residuals(lm(educ ~ KWW, data = wage_data))
wage_resid <- residuals(lm(wage ~ KWW, data = wage_data))

partial_data <- data.frame(
  educ_resid = kww_resid,
  wage_resid = wage_resid
)

p3 <- ggplot(partial_data, aes(x = educ_resid, y = wage_resid)) +
  geom_point(alpha = 0.4, color = "purple") +
  geom_smooth(method = "lm", se = TRUE, color = "darkred", linewidth = 1.2) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_vline(xintercept = 0, linetype = "dashed", alpha = 0.5) +
  labs(title = "Partial Regression: Education Effect After Controlling for KWW",
       subtitle = sprintf("Slope = %.2f (controlling for KWW)", coef(model2)["educ"]),
       x = "Education (residualized on KWW)",
       y = "Wage (residualized on KWW)") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11))

# Plot 4: 3D representation using color for KWW
wage_data$kww_quartile <- cut(wage_data$KWW,
                               breaks = quantile(wage_data$KWW, probs = seq(0, 1, 0.25)),
                               labels = c("Q1 (Low)", "Q2", "Q3", "Q4 (High)"),
                               include.lowest = TRUE)

p4 <- ggplot(wage_data, aes(x = educ, y = wage, color = kww_quartile)) +
  geom_point(alpha = 0.6, size = 2) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 1) +
  scale_color_brewer(palette = "RdYlBu", direction = -1) +
  labs(title = "Wage vs. Education by KWW Quartiles",
       subtitle = "Different slopes suggest KWW moderates the education-wage relationship",
       x = "Years of Education",
       y = "Monthly Wage ($)",
       color = "KWW Quartile") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11),
        legend.position = "right")

# Plot 5: Coefficient comparison plot
coef_comparison <- data.frame(
  Model = c("Without KWW Control", "With KWW Control"),
  Coefficient = c(coef(model1)["educ"], coef(model2)["educ"]),
  SE = c(summary(model1)$coefficients["educ", "Std. Error"],
         summary(model2)$coefficients["educ", "Std. Error"])
)

coef_comparison$CI_lower <- coef_comparison$Coefficient - 1.96 * coef_comparison$SE
coef_comparison$CI_upper <- coef_comparison$Coefficient + 1.96 * coef_comparison$SE

p5 <- ggplot(coef_comparison, aes(x = Model, y = Coefficient)) +
  geom_point(size = 4, color = "darkblue") +
  geom_errorbar(aes(ymin = CI_lower, ymax = CI_upper), width = 0.2, linewidth = 1) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
  labs(title = "Education Coefficient: Impact of Controlling for KWW",
       subtitle = "95% Confidence Intervals shown",
       x = "",
       y = "Education Coefficient ($/year)") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11),
        axis.text.x = element_text(size = 11))

# Plot 6: Box plots showing wage distribution by education and KWW groups
wage_data$educ_level <- cut(wage_data$educ,
                             breaks = c(0, 12, 16, 20),
                             labels = c("HS or less", "Some College", "College+"))

wage_data$kww_level <- cut(wage_data$KWW,
                            breaks = quantile(wage_data$KWW, probs = c(0, 0.5, 1)),
                            labels = c("Low KWW", "High KWW"),
                            include.lowest = TRUE)

p6 <- ggplot(wage_data, aes(x = educ_level, y = wage, fill = kww_level)) +
  geom_boxplot(alpha = 0.7) +
  scale_fill_manual(values = c("Low KWW" = "#F8766D", "High KWW" = "#00BFC4")) +
  labs(title = "Wage Distribution by Education Level and KWW",
       subtitle = "Shows the joint effect of education and KWW on wages",
       x = "Education Level",
       y = "Monthly Wage ($)",
       fill = "KWW Level") +
  theme_minimal() +
  theme(plot.title = element_text(face = "bold", size = 14),
        plot.subtitle = element_text(size = 11))

# Save all plots
ggsave("plots/01_wage_vs_education.png", p1, width = 10, height = 6, dpi = 300)
ggsave("plots/02_wage_vs_kww.png", p2, width = 10, height = 6, dpi = 300)
ggsave("plots/03_partial_regression_education.png", p3, width = 10, height = 6, dpi = 300)
ggsave("plots/04_wage_education_by_kww_quartiles.png", p4, width = 10, height = 6, dpi = 300)
ggsave("plots/05_coefficient_comparison.png", p5, width = 8, height = 6, dpi = 300)
ggsave("plots/06_wage_distribution_education_kww.png", p6, width = 10, height = 6, dpi = 300)

# Create a combined plot
combined_plot <- grid.arrange(p1, p2, p3, p4, p5, p6, ncol = 2)
ggsave("plots/00_combined_analysis.png", combined_plot, width = 16, height = 18, dpi = 300)

cat("\nAll plots saved to 'plots/' directory!\n")

# ==============================================================================
# 6. FORMAL HYPOTHESIS TEST
# ==============================================================================

cat("\n=== FORMAL HYPOTHESIS TEST ===\n\n")
cat("Null Hypothesis (H0): The coefficient on education is zero after controlling for KWW\n")
cat("Alternative Hypothesis (H1): The coefficient on education is non-zero after controlling for KWW\n\n")

t_stat <- summary(model2)$coefficients["educ", "t value"]
p_value <- summary(model2)$coefficients["educ", "Pr(>|t|)"]

cat(sprintf("t-statistic: %.3f\n", t_stat))
cat(sprintf("p-value: %.4f\n\n", p_value))

if (p_value < 0.05) {
  cat("Result: REJECT the null hypothesis at the 5% significance level.\n")
  cat("Conclusion: Education has a statistically significant effect on wages\n")
  cat("even after controlling for KWW.\n\n")
} else {
  cat("Result: FAIL TO REJECT the null hypothesis at the 5% significance level.\n")
  cat("Conclusion: Education does NOT have a statistically significant effect on wages\n")
  cat("after controlling for KWW.\n\n")
}

# Compare the relative importance of education vs KWW
cat("=== RELATIVE IMPORTANCE: EDUCATION vs KWW ===\n\n")

# Standardized coefficients (beta coefficients)
sd_educ <- sd(wage_data$educ)
sd_kww <- sd(wage_data$KWW)
sd_wage <- sd(wage_data$wage)

beta_educ <- coef(model2)["educ"] * (sd_educ / sd_wage)
beta_kww <- coef(model2)["KWW"] * (sd_kww / sd_wage)

cat("Standardized coefficients (beta):\n")
cat(sprintf("  Education: %.3f\n", beta_educ))
cat(sprintf("  KWW: %.3f\n\n", beta_kww))

if (abs(beta_kww) > abs(beta_educ)) {
  cat("Interpretation: KWW has a LARGER standardized effect on wages than education.\n")
  cat("This suggests that KWW is a more important predictor of wages when both\n")
  cat("variables are measured in standard deviation units.\n\n")
} else {
  cat("Interpretation: Education has a LARGER standardized effect on wages than KWW.\n\n")
}

# ==============================================================================
# 7. SUMMARY TABLE
# ==============================================================================

cat("\n=== REGRESSION RESULTS TABLE ===\n")
cat("(Suitable for publication)\n\n")

# Create a summary table using stargazer
stargazer(model1, model2, model3, model4,
          type = "text",
          title = "Regression Analysis: Education, KWW, and Wages",
          column.labels = c("Education Only", "Educ + KWW", "KWW Only", "Full Model"),
          dep.var.labels = "Monthly Wage ($)",
          covariate.labels = c("Education (years)", "KWW Score", "Experience",
                               "Tenure", "Married", "Black", "South", "Urban"),
          omit.stat = c("f", "ser"),
          star.cutoffs = c(0.05, 0.01, 0.001),
          notes = "* p<0.05; ** p<0.01; *** p<0.001")

# ==============================================================================
# 8. FINAL CONCLUSIONS
# ==============================================================================

cat("\n\n" , paste(rep("=", 80), collapse = ""), "\n")
cat("FINAL CONCLUSIONS\n")
cat(paste(rep("=", 80), collapse = ""), "\n\n")

cat("Research Question: Do workers with higher years of education earn higher wages\n")
cat("than those with less education, even after accounting for KWW scores?\n\n")

if (p_value < 0.05 && coef2_educ[1] > 0) {
  cat("FINDING: YES, education remains a significant predictor of wages even after\n")
  cat("controlling for KWW.\n\n")
  cat(sprintf("- Each additional year of education is associated with a $%.2f increase\n", coef2_educ[1]))
  cat("  in monthly wages, holding KWW constant.\n")
  cat(sprintf("- However, the effect is reduced by %.1f%% when KWW is included,\n", abs(pct_change)))
  cat("  suggesting KWW explains part of the education-wage relationship.\n")
  cat(sprintf("- KWW also has a significant effect: each 1-point increase in KWW is\n"))
  cat(sprintf("  associated with a $%.2f increase in wages.\n\n", coef2_kww[1]))
} else if (p_value < 0.05 && coef2_educ[1] < 0) {
  cat("FINDING: Surprisingly, education has a NEGATIVE effect on wages after\n")
  cat("controlling for KWW (supporting the hypothesis).\n\n")
  cat("This suggests that KWW is the primary driver of wages, and when KWW is\n")
  cat("held constant, education itself may not contribute to higher wages.\n\n")
} else {
  cat("FINDING: NO, education does NOT have a statistically significant effect on\n")
  cat("wages after controlling for KWW (supporting the hypothesis).\n\n")
  cat("This finding suggests that:\n")
  cat("1. The observed relationship between education and wages may be primarily\n")
  cat("   due to the correlation between education and KWW.\n")
  cat("2. KWW (knowledge of world work) is a better predictor of wages than\n")
  cat("   years of education alone.\n")
  cat("3. Workers' ability, as measured by KWW, rather than credential accumulation,\n")
  cat("   is what determines their earning potential.\n\n")
}

cat("\nIMPLICATIONS:\n")
cat("- Policy makers should consider that cognitive ability and practical knowledge\n")
cat("  (KWW) may be as important as formal education credentials.\n")
cat("- Educational interventions should focus on developing actual skills and\n")
cat("  knowledge rather than just years of schooling.\n")
cat("- Employer screening practices might benefit from assessing actual ability\n")
cat("  rather than relying solely on educational credentials.\n\n")

cat(paste(rep("=", 80), collapse = ""), "\n")
cat("Analysis complete! All results and visualizations have been generated.\n")
cat(paste(rep("=", 80), collapse = ""), "\n")
