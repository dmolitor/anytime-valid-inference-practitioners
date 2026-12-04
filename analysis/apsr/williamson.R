suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(751513)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the two pooled treatment effects in the main family-history
# results figure and the pooled-analysis section of the official Stata code:
# 0.102 for less-restrictive immigration support and 2.40 for the immigrant
# feeling thermometer. The official regressions use vce(robust); the figure
# displays 95% CIs, so alpha = 0.05 is two-sided.
williamson_findings <- bind_rows(
  analyze_spec(
    williamson,
    support_less_restrictive_immigration ~ family_history_treatment,
    "family_history_treatment",
    "Support for less restrictive immigration",
    "Williamson et al. (2021)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 100
  ),
  analyze_spec(
    williamson,
    immigrant_feeling_thermometer ~ family_history_treatment,
    "family_history_treatment",
    "Immigrant feeling thermometer",
    "Williamson et al. (2021)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 100
  )
)

write_csv(
  williamson_findings,
  here("tables", "apsr", "williamson.csv")
)
