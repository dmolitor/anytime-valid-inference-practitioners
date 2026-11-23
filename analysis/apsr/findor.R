suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(45166)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 1's two main analyses in the "Main analysis" section of
# the supplement (and the two Study 1 panels in the main-text results figure).
# The OLS treatment coefficients should be 2.71 for the community-well outcome
# and 3.03 for welfare-policy support. The published lm() specifications use
# conventional OLS SEs and two-sided alpha = 0.05.
findor_findings <- bind_rows(
  analyze_spec(
    filter(findor, experiment == "Community well"),
    outcome ~ treatment,
    "treatment",
    "Non-Roma rather than Roma settlement: community well",
    "Findor et al. (2023)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  ),
  analyze_spec(
    filter(findor, experiment == "Welfare policies"),
    outcome ~ treatment,
    "treatment",
    "Exclude rather than include Roma settlements: welfare policies",
    "Findor et al. (2023)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
)

write_csv(findor_findings, here("tables", "apsr", "findor.csv"))
