# Injury Incidence Calculator

An R package for calculating injury incidence rates with confidence intervals, commonly used in sports medicine and epidemiological research.

## Features

- Calculate basic injury incidence rates with confidence intervals
- Athlete-exposure based calculations
- Person-time based calculations (person-years, person-hours, etc.)
- Compare incidence rates between two groups
- Calculate incidence rate ratios (IRR)
- Process data from data frames
- Automatic confidence interval calculation using Poisson distribution

## Installation

No installation required. Simply source the R script:

```r
source("injury_incidence.R")
```

## Functions

### 1. `calculate_incidence()`

Basic incidence rate calculation.

**Parameters:**
- `injuries`: Number of injuries (numeric)
- `exposure`: Total exposure time (numeric)
- `multiplier`: Multiplier for rate (default: 1000)
- `conf_level`: Confidence level for CI (default: 0.95)

**Example:**
```r
result <- calculate_incidence(injuries = 25, exposure = 10000, multiplier = 1000)
print(result)
```

### 2. `calculate_ae_incidence()`

Calculate incidence per athlete-exposures (AE).

**Parameters:**
- `injuries`: Number of injuries
- `athlete_exposures`: Total athlete-exposures
- `per_ae`: Rate per AE (default: 1000)
- `conf_level`: Confidence level (default: 0.95)

**Example:**
```r
result <- calculate_ae_incidence(injuries = 42, athlete_exposures = 15000)
print(result)
```

### 3. `calculate_person_time_incidence()`

Calculate incidence per person-time.

**Parameters:**
- `injuries`: Number of injuries
- `person_time`: Total person-time
- `time_unit`: Unit of time (e.g., "years", "hours", "days")
- `multiplier`: Multiplier for rate (default: 1000)
- `conf_level`: Confidence level (default: 0.95)

**Example:**
```r
result <- calculate_person_time_incidence(
  injuries = 18,
  person_time = 5000,
  time_unit = "years",
  multiplier = 1000
)
print(result)
```

### 4. `calculate_incidence_from_data()`

Calculate incidence from a data frame.

**Parameters:**
- `data`: Data frame containing injury data
- `injury_col`: Name of column containing injury indicator (0/1 or TRUE/FALSE)
- `exposure_col`: Name of column containing exposure time
- `multiplier`: Multiplier for rate (default: 1000)
- `conf_level`: Confidence level (default: 0.95)

**Example:**
```r
injury_data <- data.frame(
  participant_id = 1:100,
  injury = c(rep(1, 15), rep(0, 85)),
  exposure_hours = runif(100, 50, 200)
)

result <- calculate_incidence_from_data(
  data = injury_data,
  injury_col = "injury",
  exposure_col = "exposure_hours",
  multiplier = 1000
)
print(result)
```

### 5. `compare_incidence()`

Compare incidence rates between two groups and calculate incidence rate ratio.

**Parameters:**
- `injuries1`: Number of injuries in group 1
- `exposure1`: Exposure in group 1
- `injuries2`: Number of injuries in group 2
- `exposure2`: Exposure in group 2
- `multiplier`: Multiplier for rates (default: 1000)
- `conf_level`: Confidence level (default: 0.95)

**Example:**
```r
comparison <- compare_incidence(
  injuries1 = 30, exposure1 = 8000,
  injuries2 = 15, exposure2 = 8000,
  multiplier = 1000
)
print(comparison)
```

## Output Format

All functions return structured results with:
- Incidence rate
- Lower and upper confidence intervals
- Number of injuries
- Total exposure
- Rate description

## Statistical Methods

- **Confidence Intervals**: Calculated using the Poisson distribution (exact method)
- **Incidence Rate Ratio**: Calculated using log transformation with normal approximation

## Example Output

```
=== Injury Incidence Rate ===

Injuries: 25
Exposure: 10000.00
Incidence Rate: 2.50 per 1000 exposures
95% CI: (1.62, 3.67)
```

## Common Use Cases

### Sports Medicine
- Calculate injury rates per 1000 athlete-exposures
- Compare injury rates between seasons or teams
- Analyze injury trends over time

### Epidemiology
- Calculate disease incidence per person-years
- Compare incidence between intervention and control groups
- Analyze temporal trends in disease occurrence

## Requirements

- R (version 3.6.0 or higher recommended)
- stats package (included in base R)

## License

MIT License

## Author

Created for injury surveillance and epidemiological research.
