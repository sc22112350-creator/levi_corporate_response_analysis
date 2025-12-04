# Quick Start Guide

## Question Being Answered

**Do workers with higher education earn more than those with less education, even after accounting for their knowledge and ability (KWW score)?**

## Hypothesis

Education does NOT lead to higher wages once we control for a worker's actual knowledge and ability (KWW score). It's the ability that matters, not the years of schooling.

## Run the Analysis

### Option 1: Use the Helper Script (Recommended)
```bash
./run_analysis.sh
```

This script will:
- Check if R is installed
- Check for required packages
- Offer to install missing packages
- Run the analysis
- Report results location

### Option 2: Run Directly in R
```r
# In R or RStudio
source("education_wages_analysis.R")
```

### Option 3: Command Line
```bash
Rscript education_wages_analysis.R
```

## What You'll Get

### Console Output
- Detailed regression results
- Statistical tests
- Interpretation of findings

### Visualizations (in `plots/` folder)
1. Wage vs. Education relationship
2. Wage vs. KWW relationship
3. Partial regression plot (KEY: shows education effect after controlling for KWW)
4. Wage by education levels, split by KWW
5. Coefficient comparison chart
6. Distribution of wages by education and KWW groups

## Quick Interpretation

Look for these key results:

### 1. Education Coefficient in Model 2
```
After controlling for KWW:
  educ: [coefficient value] (p-value: X.XXX)
```

- **If p-value > 0.05**: Your hypothesis is SUPPORTED
  - Education doesn't significantly affect wages after controlling for KWW
  - Ability (KWW) is what really matters

- **If p-value < 0.05 BUT coefficient dropped a lot**: Partially supported
  - Education still matters but much less than before
  - Both credentials and ability matter

- **If p-value < 0.05 AND coefficient stayed high**: Hypothesis NOT supported
  - Education has strong independent effect beyond ability

### 2. Coefficient Reduction
```
Change in education coefficient: -XX%
```

- More than -60%: Strong support for hypothesis
- -30% to -60%: Moderate support
- Less than -30%: Weak support

### 3. Standardized Coefficients (Beta)
```
Education: 0.XXX
KWW: 0.XXX
```

- If KWW > Education: Ability is more important (supports hypothesis)
- If Education > KWW: Credentials are more important (contradicts hypothesis)

## Files Included

| File | Purpose |
|------|---------|
| `education_wages_analysis.R` | Main analysis script |
| `run_analysis.sh` | Helper script to check dependencies and run analysis |
| `EDUCATION_WAGES_README.md` | Detailed documentation |
| `INTERPRETATION_GUIDE.md` | Comprehensive guide to understanding results |
| `QUICKSTART.md` | This file - quick reference |

## Prerequisites

- **R** (version 3.5 or higher)
- **R Packages**: wooldridge, ggplot2, dplyr, gridExtra, stargazer, car

Install packages:
```r
install.packages(c("wooldridge", "ggplot2", "dplyr", "gridExtra", "stargazer", "car"))
```

## Expected Runtime

- Package installation: 2-5 minutes (first time only)
- Analysis execution: 30-60 seconds
- Plot generation: 15-30 seconds

**Total**: < 1 minute after initial setup

## Troubleshooting

### "R not found"
Install R from https://www.r-project.org/

### "Package not found"
Run:
```r
install.packages(c("wooldridge", "ggplot2", "dplyr", "gridExtra", "stargazer", "car"))
```

### "Cannot open file"
Make sure you're in the directory containing `education_wages_analysis.R`

### Plots not showing
Check the `plots/` directory - they're saved as PNG files

## Need More Help?

1. **Understanding results**: See `INTERPRETATION_GUIDE.md`
2. **Technical details**: See `EDUCATION_WAGES_README.md`
3. **Statistical concepts**: Consult an introductory econometrics textbook

## Citation

Dataset from:
> Blackburn, M., & Neumark, D. (1992). Unobserved ability, efficiency wages, and interindustry wage differentials. *Quarterly Journal of Economics*, 107(4), 1421-1436.

---

**Ready to run?** Execute `./run_analysis.sh` and you'll have results in under a minute!
