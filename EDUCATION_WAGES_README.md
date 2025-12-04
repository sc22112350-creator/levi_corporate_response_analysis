# Education, KWW, and Wages Analysis

## Research Question

**Do workers with higher years of education earn higher wages than those with less years of education, even after accounting for their knowledge of world work score (KWW)?**

## Hypothesis

After adjusting for KWW, workers with greater years of education do not consistently earn more than workers with lesser years of education. It is a worker's KWW score that better reflects a worker's ability to obtain a higher wage.

## Dataset

- **Source**: Wooldridge "wage2" dataset
- **Original Study**: M. Blackburn and D. Neumark (1992), "Unobserved Ability, Efficiency Wages, and Interindustry Wage Differentials"
- **Key Variables**:
  - `wage`: Monthly earnings
  - `educ`: Years of education
  - `KWW`: Knowledge of World Work test score
  - Additional controls: experience, tenure, demographic variables

## How to Run the Analysis

### Prerequisites

Install R and the required packages:

```r
# Install packages if not already installed
install.packages("wooldridge")
install.packages("ggplot2")
install.packages("dplyr")
install.packages("gridExtra")
install.packages("stargazer")
install.packages("car")
```

### Running the Analysis

#### Option 1: In RStudio
1. Open `education_wages_analysis.R` in RStudio
2. Click "Source" or press Ctrl+Shift+Enter (Cmd+Shift+Return on Mac)
3. Results will appear in the console and plots will be saved to the `plots/` directory

#### Option 2: From R Console
```r
source("education_wages_analysis.R")
```

#### Option 3: From Command Line
```bash
Rscript education_wages_analysis.R
```

## Analysis Components

The script performs the following analyses:

### 1. **Exploratory Data Analysis**
   - Descriptive statistics
   - Summary by education level
   - Correlation matrix

### 2. **Regression Models**
   - **Model 1**: Wage ~ Education (unconditional effect)
   - **Model 2**: Wage ~ Education + KWW (main test)
   - **Model 3**: Wage ~ KWW (for comparison)
   - **Model 4**: Full model with demographic controls

### 3. **Hypothesis Testing**
   - Formal t-tests for education coefficient
   - Comparison of effect sizes
   - Standardized coefficients (beta weights)
   - R-squared comparisons

### 4. **Diagnostics**
   - Multicollinearity checks (VIF)
   - Residual analysis
   - Model fit statistics

### 5. **Visualizations**
   The script generates 6 main plots plus 1 combined plot:

   1. **Wage vs. Education** (unconditional relationship)
   2. **Wage vs. KWW** (unconditional relationship)
   3. **Partial Regression Plot** (education effect after controlling for KWW)
   4. **Wage vs. Education by KWW Quartiles** (interaction visualization)
   5. **Coefficient Comparison** (education effect with/without KWW control)
   6. **Box Plots** (wage distribution by education and KWW groups)
   7. **Combined Plot** (all 6 plots in one figure)

## Output

### Console Output
The script prints comprehensive results including:
- Summary statistics
- Regression coefficients and significance tests
- Hypothesis test results
- Interpretation of findings
- Final conclusions

### Saved Files
All visualizations are saved in the `plots/` directory:
- Individual plots (PNG format, 300 DPI)
- Combined analysis plot
- Ready for publication or presentation

## Key Questions Answered

1. **What is the unconditional relationship between education and wages?**
   - Shown in Model 1 and Plot 1

2. **Does education still predict wages after controlling for KWW?**
   - Tested in Model 2 with formal hypothesis test

3. **How much does the education effect change when KWW is included?**
   - Quantified as percentage change in coefficient

4. **Which is more important: education or KWW?**
   - Compared using standardized coefficients (beta weights)

5. **Is there multicollinearity between education and KWW?**
   - Assessed using Variance Inflation Factors (VIF)

## Expected Results

Based on the hypothesis, we expect to find:

1. Education has a **significant positive effect** on wages without controls
2. After controlling for KWW, the education effect:
   - May become **statistically insignificant**, OR
   - May remain significant but **substantially reduced in magnitude**
3. KWW should have a **strong independent effect** on wages
4. KWW may be a **better predictor** than education (higher standardized coefficient)

## Interpretation Guide

### If Education Coefficient Becomes Insignificant
This **supports the hypothesis**: KWW, not education credentials, is what truly drives wages. The education-wage relationship exists primarily because education is correlated with KWW.

### If Education Coefficient Remains Significant
This **partially refutes the hypothesis**: Education has an effect on wages beyond what is captured by KWW. Both education credentials and measured ability contribute to wages.

### Standardized Coefficients (Beta Weights)
- Beta > 0.3: Strong effect
- Beta 0.1-0.3: Moderate effect
- Beta < 0.1: Weak effect

Compare the beta weights of education and KWW to determine which has stronger predictive power.

## Statistical Significance Levels

- p < 0.001: *** (highly significant)
- p < 0.01: ** (very significant)
- p < 0.05: * (significant)
- p ≥ 0.05: not significant

## Limitations

1. **Observational Data**: Cannot establish causation
2. **Omitted Variables**: May be other unobserved factors affecting wages
3. **Sample Selection**: Results may not generalize to all populations
4. **Measurement**: KWW is one measure of ability; other dimensions may exist

## Further Extensions

Consider exploring:
- Non-linear relationships (quadratic education terms)
- Interaction effects (education × KWW)
- Returns to education by KWW level
- Alternative ability measures (IQ scores in dataset)
- Industry and occupation controls

## References

Blackburn, M., & Neumark, D. (1992). Unobserved ability, efficiency wages, and interindustry wage differentials. *Quarterly Journal of Economics*, 107(4), 1421-1436.

Wooldridge, J. M. (2016). *Introductory Econometrics: A Modern Approach* (6th ed.). Cengage Learning.

## Contact

For questions about the analysis methodology or interpretation, please refer to standard econometrics textbooks or consult with a statistician.

---

**Analysis Script**: `education_wages_analysis.R`
**Last Updated**: December 2025
