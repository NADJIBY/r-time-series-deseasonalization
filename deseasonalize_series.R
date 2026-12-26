# -----------------------------------------------
# Quarterly Time Series Deseasonalization in R
# Method: Log-additive classical decomposition
# (equivalent to a multiplicative model on original scale)
# -----------------------------------------------

library(zoo)
library(ggplot2)
library(gridExtra)

# 1. Load the data (relative path)
data_path <- "data/traffic_data_serie_temporelles.csv"
if (!file.exists(data_path)) {
  stop("Data file not found: ", data_path,
       "\nPlace your CSV inside the 'data/' folder with a 'Value' column and quarterly date in column 1.")
}

traffic_data <- read.csv(data_path)

# 2. Create quarterly index (1, 2, 3, 4 repeating)
traffic_data$Quarter <- rep(1:4, length.out = nrow(traffic_data))

# Parse quarterly time axis (expects format like "2020Q1")
time_axis <- as.yearqtr(traffic_data[[1]], format = "%YQ%q")

# 3. Log transformation
traffic_data$log_serie <- log(traffic_data$Value)

# 4. Centered Moving Average (CMA)
# Note: rollmean(..., k = 4) provides a simple 4-quarter moving average.
traffic_data$CMA <- zoo::rollmean(traffic_data$log_serie, k = 4, fill = NA, align = "center")

# 5. Deviations from trend (Ecarts)
traffic_data$Ecarts <- traffic_data$log_serie - traffic_data$CMA

# 6. Average seasonal factor per quarter
mean_ecarts <- tapply(traffic_data$Ecarts, traffic_data$Quarter, function(x) mean(x, na.rm = TRUE))
traffic_data$Mean_Ecarts <- as.numeric(mean_ecarts[as.character(traffic_data$Quarter)])

# 7. Seasonally adjusted series (log scale)
traffic_data$serie_corrige <- traffic_data$log_serie - traffic_data$Mean_Ecarts

# 8. Seasonal component and residuals
traffic_data$saisonnalite <- traffic_data$log_serie - traffic_data$serie_corrige
traffic_data$Residus <- traffic_data$log_serie - traffic_data$CMA - traffic_data$saisonnalite

# -----------------------------------------------
# Plots
# -----------------------------------------------

# Log Series vs. Deseasonalized Series
ggplot(traffic_data, aes(x = time_axis)) +
  geom_line(aes(y = log_serie, color = "Log Series"), linewidth = 1.1) +
  geom_line(aes(y = serie_corrige, color = "Deseasonalized"), linewidth = 1.1) +
  labs(title = "Log Series vs. Seasonally Adjusted Series",
       x = "Time (Quarterly)", y = "Log Value", color = "") +
  theme_minimal()

# Seasonal component
ggplot(traffic_data, aes(x = time_axis, y = saisonnalite)) +
  geom_line(color = "purple", linewidth = 1.1) +
  labs(title = "Seasonal Component",
       x = "Time (Quarterly)", y = "Seasonality") +
  theme_minimal()

# Residuals
ggplot(traffic_data, aes(x = time_axis, y = Residus)) +
  geom_line(color = "darkgreen", linewidth = 1.1) +
  labs(title = "Residuals",
       x = "Time (Quarterly)", y = "Residuals") +
  theme_minimal()

# Reconstruction check: (CMA + Residuals + Seasonality) vs. log_serie
traffic_data$Sum_Components <- traffic_data$CMA + traffic_data$Residus + traffic_data$saisonnalite

plot1 <- ggplot(traffic_data, aes(x = time_axis, y = Sum_Components)) +
  geom_line(color = "blue", linewidth = 1.1) +
  labs(title = "Reconstructed Series (CMA + Residuals + Seasonality)",
       x = "Time", y = "Total") +
  theme_minimal()

plot2 <- ggplot(traffic_data, aes(x = time_axis, y = log_serie)) +
  geom_line(color = "red", linewidth = 1.1) +
  labs(title = "Original Log Series",
       x = "Time", y = "log_serie") +
  theme_minimal()

gridExtra::grid.arrange(plot1, plot2, ncol = 1)

# -----------------------------------------------
# Optional: Save outputs
# -----------------------------------------------
# write.csv(traffic_data, "outputs/deseasonalized_traffic_data.csv", row.names = FALSE)