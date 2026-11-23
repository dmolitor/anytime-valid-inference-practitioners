suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(436744)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: compare the three treatment coefficients with
# Table 2, Panel A, Column 1 (Individual Difference-in-means).
# The paper uses two-sided 5% inference; SEs are clustered by market.
martin_alpha <- 0.05

# Treatment was assigned in 32 four-market blocks, so evaluate after every
# four additional market clusters.
martin_eval_n <- 4

martin_findings <- analyze_spec(
  martin,
  recent_receipt ~ bottom_up + top_down + combined + block + enumerator,
  c("bottom_up", "top_down", "combined"),
  c("Bottom-up treatment", "Top-down treatment", "Combined treatment"),
  "Martin et al. (2026)",
  cluster = "market",
  alpha = martin_alpha,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = martin_eval_n
)

write_csv(martin_findings, here("tables", "apsr", "martin.csv"))
