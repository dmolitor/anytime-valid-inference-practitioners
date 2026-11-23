suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(784372)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: both pooled specifications in Table 1. Column 1 estimates the
# partisan-agreement effect; column 2 adds incumbent-party assignment and its
# interaction with partisan agreement. Both models pool the two experiments and
# six outcomes and include outcome and study fixed effects. Table 1 constructs
# HC2 robust SEs using starprep() without a clusters argument. Respondents remain
# the sequential arrival unit. The table reports p-values, so use two-sided
# alpha = 0.05.
joseph_alpha <- 0.05
joseph_eval_n <- 50

joseph_findings <- bind_rows(
  analyze_spec(
    joseph,
    value ~ agreement + outcome + study,
    "agreement",
    "Table 1, column 1: Partisan Agreement",
    "Joseph et al. (2026)",
    order_cluster = "respondent_id",
    vcov_estimator = "HC2",
    alpha = joseph_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = joseph_eval_n
  ),
  analyze_spec(
    joseph,
    value ~ agreement * incumbent + outcome + study,
    c("agreement", "incumbent", "agreement:incumbent"),
    c(
      "Table 1, column 2: Partisan Agreement",
      "Table 1, column 2: Incumbent Party",
      "Table 1, column 2: Partisan Agreement x Incumbent Party"
    ),
    "Joseph et al. (2026)",
    order_cluster = "respondent_id",
    vcov_estimator = "HC2",
    alpha = joseph_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = joseph_eval_n
  )
)

write_csv(joseph_findings, here("tables", "apsr", "joseph.csv"))
