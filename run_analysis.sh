#!/bin/bash

# ==============================================================================
# Education, KWW, and Wages Analysis Runner
# ==============================================================================
# This script checks for R installation and required packages,
# then runs the wage analysis.
# ==============================================================================

echo "=========================================="
echo "Education & Wages Analysis Setup"
echo "=========================================="
echo

# Check if R is installed
if ! command -v R &> /dev/null; then
    echo "❌ ERROR: R is not installed."
    echo
    echo "Please install R from: https://www.r-project.org/"
    echo
    echo "Installation instructions:"
    echo "  - Ubuntu/Debian: sudo apt-get install r-base"
    echo "  - macOS: brew install r"
    echo "  - Windows: Download from https://cran.r-project.org/bin/windows/base/"
    echo
    exit 1
fi

echo "✓ R is installed"
R_VERSION=$(R --version | head -n 1)
echo "  Version: $R_VERSION"
echo

# Check if Rscript is available
if ! command -v Rscript &> /dev/null; then
    echo "❌ ERROR: Rscript is not available."
    echo "Please ensure R is properly installed."
    exit 1
fi

echo "✓ Rscript is available"
echo

# Check for required packages
echo "Checking for required R packages..."
echo

cat > /tmp/check_packages.R << 'EOF'
required_packages <- c("wooldridge", "ggplot2", "dplyr", "gridExtra", "stargazer", "car")
missing_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]

if(length(missing_packages) > 0) {
  cat("\n❌ Missing packages:\n")
  for(pkg in missing_packages) {
    cat("  -", pkg, "\n")
  }
  cat("\nTo install missing packages, run this in R:\n")
  cat("install.packages(c(")
  cat(paste0('"', missing_packages, '"', collapse=", "))
  cat("))\n\n")
  cat("Or run this command:\n")
  cat(sprintf("Rscript -e 'install.packages(c(\"%s\"), repos=\"https://cran.r-project.org\")'\n\n",
              paste(missing_packages, collapse='", "')))
  quit(status=1)
} else {
  cat("✓ All required packages are installed\n\n")
  quit(status=0)
}
EOF

Rscript /tmp/check_packages.R
PACKAGES_OK=$?

if [ $PACKAGES_OK -ne 0 ]; then
    echo
    echo "Would you like to install missing packages now? (y/n)"
    read -r INSTALL_RESPONSE

    if [ "$INSTALL_RESPONSE" = "y" ] || [ "$INSTALL_RESPONSE" = "Y" ]; then
        echo
        echo "Installing missing packages..."
        Rscript -e 'required_packages <- c("wooldridge", "ggplot2", "dplyr", "gridExtra", "stargazer", "car"); missing_packages <- required_packages[!(required_packages %in% installed.packages()[,"Package"])]; if(length(missing_packages) > 0) install.packages(missing_packages, repos="https://cran.r-project.org")'

        if [ $? -eq 0 ]; then
            echo "✓ Packages installed successfully"
            echo
        else
            echo "❌ Package installation failed"
            exit 1
        fi
    else
        echo
        echo "Cannot proceed without required packages. Exiting."
        exit 1
    fi
fi

# Run the analysis
echo "=========================================="
echo "Running Analysis..."
echo "=========================================="
echo

if [ ! -f "education_wages_analysis.R" ]; then
    echo "❌ ERROR: education_wages_analysis.R not found in current directory"
    echo "Please ensure you are in the correct directory."
    exit 1
fi

# Create plots directory if it doesn't exist
mkdir -p plots

# Run the R script
Rscript education_wages_analysis.R

if [ $? -eq 0 ]; then
    echo
    echo "=========================================="
    echo "✓ Analysis Complete!"
    echo "=========================================="
    echo
    echo "Results:"
    echo "  - Console output above shows regression results"
    echo "  - Plots saved in: ./plots/"
    echo
    echo "Generated files:"
    ls -lh plots/*.png 2>/dev/null | awk '{print "  - " $9 " (" $5 ")"}'
    echo
    echo "Next steps:"
    echo "  1. Review the console output above"
    echo "  2. Open the plots in the 'plots/' directory"
    echo "  3. Refer to INTERPRETATION_GUIDE.md for help understanding results"
    echo
else
    echo
    echo "=========================================="
    echo "❌ Analysis Failed"
    echo "=========================================="
    echo
    echo "Please check the error messages above."
    echo "Common issues:"
    echo "  - Missing data files"
    echo "  - Package compatibility problems"
    echo "  - Syntax errors in R script"
    echo
    exit 1
fi
