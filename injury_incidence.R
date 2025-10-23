# Injury Incidence Calculator
#
# This script provides functions to calculate injury incidence rates
# commonly used in sports medicine and epidemiology research.

# Load required libraries
if (!require("stats")) install.packages("stats")

#' Calculate Injury Incidence Rate
#'
#' Calculates the injury incidence rate with confidence intervals
#'
#' @param injuries Number of injuries (numeric)
#' @param exposure Total exposure time (numeric)
#' @param multiplier Multiplier for rate (default: 1000 for per 1000 exposures)
#' @param conf_level Confidence level for CI (default: 0.95)
#' @return List containing incidence rate and confidence intervals
#'
#' @examples
#' calculate_incidence(25, 10000, multiplier = 1000)
calculate_incidence <- function(injuries, exposure, multiplier = 1000, conf_level = 0.95) {

  # Input validation
  if (!is.numeric(injuries) || !is.numeric(exposure)) {
    stop("Injuries and exposure must be numeric values")
  }

  if (injuries < 0 || exposure <= 0) {
    stop("Injuries must be non-negative and exposure must be positive")
  }

  if (conf_level <= 0 || conf_level >= 1) {
    stop("Confidence level must be between 0 and 1")
  }

  # Calculate incidence rate
  incidence_rate <- (injuries / exposure) * multiplier

  # Calculate confidence intervals using Poisson distribution
  alpha <- 1 - conf_level

  # Lower and upper bounds for the number of injuries
  lower_injuries <- qchisq(alpha/2, 2*injuries) / 2
  upper_injuries <- qchisq(1 - alpha/2, 2*(injuries + 1)) / 2

  # Convert to incidence rates
  lower_ci <- (lower_injuries / exposure) * multiplier
  upper_ci <- (upper_injuries / exposure) * multiplier

  # Return results
  results <- list(
    injuries = injuries,
    exposure = exposure,
    incidence_rate = incidence_rate,
    lower_ci = lower_ci,
    upper_ci = upper_ci,
    conf_level = conf_level,
    multiplier = multiplier,
    rate_per = paste0("per ", multiplier, " exposures")
  )

  class(results) <- "incidence"
  return(results)
}


#' Print method for incidence objects
#'
#' @param x An incidence object
#' @param ... Additional arguments
print.incidence <- function(x, ...) {
  cat("\n=== Injury Incidence Rate ===\n\n")
  cat(sprintf("Injuries: %d\n", x$injuries))
  cat(sprintf("Exposure: %.2f\n", x$exposure))
  cat(sprintf("Incidence Rate: %.2f %s\n", x$incidence_rate, x$rate_per))
  cat(sprintf("%d%% CI: (%.2f, %.2f)\n\n", x$conf_level * 100, x$lower_ci, x$upper_ci))
}


#' Calculate Incidence Rate per Athlete-Exposures
#'
#' Specifically for sports injury research using athlete-exposures (AE)
#'
#' @param injuries Number of injuries
#' @param athlete_exposures Total athlete-exposures
#' @param per_ae Rate per AE (default: 1000)
#' @param conf_level Confidence level (default: 0.95)
#' @return Incidence object
calculate_ae_incidence <- function(injuries, athlete_exposures, per_ae = 1000, conf_level = 0.95) {
  result <- calculate_incidence(injuries, athlete_exposures, per_ae, conf_level)
  result$rate_per <- paste0("per ", per_ae, " athlete-exposures")
  return(result)
}


#' Calculate Incidence Rate per Person-Time
#'
#' For epidemiological studies using person-years or person-hours
#'
#' @param injuries Number of injuries
#' @param person_time Total person-time
#' @param time_unit Unit of time (e.g., "years", "hours", "days")
#' @param multiplier Multiplier for rate
#' @param conf_level Confidence level (default: 0.95)
#' @return Incidence object
calculate_person_time_incidence <- function(injuries, person_time,
                                           time_unit = "years",
                                           multiplier = 1000,
                                           conf_level = 0.95) {
  result <- calculate_incidence(injuries, person_time, multiplier, conf_level)
  result$rate_per <- paste0("per ", multiplier, " person-", time_unit)
  return(result)
}


#' Calculate Incidence from Data Frame
#'
#' Calculate incidence rates from a data frame with injury data
#'
#' @param data Data frame containing injury data
#' @param injury_col Name of column containing injury indicator (0/1 or TRUE/FALSE)
#' @param exposure_col Name of column containing exposure time
#' @param multiplier Multiplier for rate (default: 1000)
#' @param conf_level Confidence level (default: 0.95)
#' @return Incidence object
calculate_incidence_from_data <- function(data, injury_col, exposure_col,
                                         multiplier = 1000, conf_level = 0.95) {

  if (!injury_col %in% names(data)) {
    stop(paste("Column", injury_col, "not found in data"))
  }

  if (!exposure_col %in% names(data)) {
    stop(paste("Column", exposure_col, "not found in data"))
  }

  injuries <- sum(data[[injury_col]], na.rm = TRUE)
  exposure <- sum(data[[exposure_col]], na.rm = TRUE)

  return(calculate_incidence(injuries, exposure, multiplier, conf_level))
}


#' Compare Incidence Rates
#'
#' Calculate incidence rate ratio and compare two groups
#'
#' @param injuries1 Number of injuries in group 1
#' @param exposure1 Exposure in group 1
#' @param injuries2 Number of injuries in group 2
#' @param exposure2 Exposure in group 2
#' @param multiplier Multiplier for rates
#' @param conf_level Confidence level
#' @return List with comparison results
compare_incidence <- function(injuries1, exposure1, injuries2, exposure2,
                             multiplier = 1000, conf_level = 0.95) {

  # Calculate individual incidence rates
  inc1 <- calculate_incidence(injuries1, exposure1, multiplier, conf_level)
  inc2 <- calculate_incidence(injuries2, exposure2, multiplier, conf_level)

  # Calculate incidence rate ratio
  irr <- inc1$incidence_rate / inc2$incidence_rate

  # Calculate confidence interval for IRR using log transformation
  log_irr <- log(irr)
  se_log_irr <- sqrt(1/injuries1 + 1/injuries2)
  z_value <- qnorm(1 - (1 - conf_level)/2)

  lower_irr <- exp(log_irr - z_value * se_log_irr)
  upper_irr <- exp(log_irr + z_value * se_log_irr)

  results <- list(
    group1 = inc1,
    group2 = inc2,
    incidence_rate_ratio = irr,
    irr_lower_ci = lower_irr,
    irr_upper_ci = upper_irr,
    conf_level = conf_level
  )

  class(results) <- "incidence_comparison"
  return(results)
}


#' Print method for incidence comparison objects
print.incidence_comparison <- function(x, ...) {
  cat("\n=== Incidence Rate Comparison ===\n\n")
  cat("Group 1:\n")
  cat(sprintf("  Incidence Rate: %.2f (95%% CI: %.2f, %.2f)\n",
              x$group1$incidence_rate, x$group1$lower_ci, x$group1$upper_ci))
  cat("\nGroup 2:\n")
  cat(sprintf("  Incidence Rate: %.2f (95%% CI: %.2f, %.2f)\n",
              x$group2$incidence_rate, x$group2$lower_ci, x$group2$upper_ci))
  cat("\nIncidence Rate Ratio (Group 1 / Group 2):\n")
  cat(sprintf("  IRR: %.2f (95%% CI: %.2f, %.2f)\n\n",
              x$incidence_rate_ratio, x$irr_lower_ci, x$irr_upper_ci))
}


# ============================================================================
# EXAMPLE USAGE
# ============================================================================

# Example 1: Basic incidence calculation
# 25 injuries over 10,000 athlete-exposures
cat("\n--- Example 1: Basic Calculation ---\n")
example1 <- calculate_incidence(injuries = 25, exposure = 10000, multiplier = 1000)
print(example1)

# Example 2: Athlete-exposure incidence
cat("\n--- Example 2: Athlete-Exposure Incidence ---\n")
example2 <- calculate_ae_incidence(injuries = 42, athlete_exposures = 15000, per_ae = 1000)
print(example2)

# Example 3: Person-years incidence
cat("\n--- Example 3: Person-Years Incidence ---\n")
example3 <- calculate_person_time_incidence(
  injuries = 18,
  person_time = 5000,
  time_unit = "years",
  multiplier = 1000
)
print(example3)

# Example 4: Comparing two groups
cat("\n--- Example 4: Comparing Two Groups ---\n")
# Group 1: 30 injuries in 8000 exposures
# Group 2: 15 injuries in 8000 exposures
comparison <- compare_incidence(
  injuries1 = 30, exposure1 = 8000,
  injuries2 = 15, exposure2 = 8000,
  multiplier = 1000
)
print(comparison)

# Example 5: Using a data frame
cat("\n--- Example 5: From Data Frame ---\n")
# Create sample data
set.seed(123)
injury_data <- data.frame(
  participant_id = 1:100,
  injury = rbinom(100, 1, 0.15),  # 15% injury rate
  exposure_hours = runif(100, 50, 200)
)

example5 <- calculate_incidence_from_data(
  data = injury_data,
  injury_col = "injury",
  exposure_col = "exposure_hours",
  multiplier = 1000
)
print(example5)

cat("\nScript completed successfully!\n")
