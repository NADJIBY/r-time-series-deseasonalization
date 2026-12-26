# Quarterly Time Series Deseasonalization in R

An R script demonstrating classical log-additive decomposition (equivalent to a multiplicative model on the original scale) to deseasonalize a quarterly time series, extract seasonal factors and residuals, and visually verify the reconstruction.

## Methodology
1. Apply a natural logarithm transformation (`log_serie`).
2. Compute a 4-quarter moving average (`CMA`) using `zoo::rollmean`.
3. Calculate deviations from the trend (`log_serie - CMA`).
4. Estimate the average seasonal effect for each quarter (`Q1`–`Q4`).
5. Subtract the seasonal effect to obtain the deseasonalized series (`serie_corrige`).
6. Extract residuals and verify reconstruction (`CMA + saisonnalite + Residus ≈ log_serie`).

## Requirements
Install the required R packages before running:
```r
install.packages(c("zoo", "ggplot2", "gridExtra"))
