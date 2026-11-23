suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(651551)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 4's causal regressions in main-text Table 5, column 1
# (racial resentment) and column 2 (Black-policy support, adjusted for the
# measured racial-resentment mediator), which also underlie Figure 2. In term
# order below, the estimates are -.037, -.082, .050, .181 in column 1 and .045,
# .047, -.042, -.057 in column 2. The mediator coefficient itself is not treated
# as an experimental finding. The author code uses robust OLS (HC1) and the
# conventional two-sided alpha = 0.05 threshold.
perez_2023_terms <- c(
  "treatment_downward",
  "treatment_downward_black",
  "treatment_downward:liberal",
  "treatment_downward_black:liberal"
)
perez_2023_treatment_formula_terms <- c(
  "treatment_downward", "treatment_downward_black", "liberal",
  "treatment_downward:liberal",
  "treatment_downward_black:liberal"
)

perez_2023_findings <- bind_rows(
  analyze_spec(
    perez_2023,
    reformulate(perez_2023_treatment_formula_terms, "racial_resentment"),
    perez_2023_terms,
    paste("Racial resentment", perez_2023_terms, sep = ": "),
    "Pérez, Robertson, and Vicuña (2023)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  ),
  analyze_spec(
    perez_2023,
    reformulate(
      c("racial_resentment", perez_2023_treatment_formula_terms),
      "black_policy_support"
    ),
    perez_2023_terms,
    paste("Black-policy support", perez_2023_terms, sep = ": "),
    "Pérez, Robertson, and Vicuña (2023)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
)

write_csv(perez_2023_findings, here("tables", "apsr", "perez_2023.csv"))
