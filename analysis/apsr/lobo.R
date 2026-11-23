suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(165883)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all five nonconstant coefficients in main-text Table 1 (the
# headline fairness model summarized in Figure 1). Read down the table: Equal
# .226 (.160), Favorable -.017 (.170), White -.304 (.125), Equal x White .528
# (.167), and Favorable x White .599 (.176). Table 1 reports conventional IID
# OLS standard errors, requested by `vcov_estimator = NULL`; conventional
# two-sided tests are aligned here at alpha = 0.05.
lobo_formula <- perceived_fairness ~ equal_treatment * white +
  favorable_treatment * white
lobo_terms <- c(
  "equal_treatment",
  "favorable_treatment",
  "white",
  "equal_treatment:white",
  "white:favorable_treatment"
)
lobo_findings <- analyze_spec(
  lobo, lobo_formula, lobo_terms,
  c(
    "Equal treatment", "Favorable treatment", "White respondent",
    "Equal treatment x white", "Favorable treatment x white"
  ),
  "Lobo and Brutger (2025)", vcov_estimator = NULL,
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas, eval_n = 50
)
write_csv(lobo_findings, here("tables", "apsr", "lobo.csv"))
