suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(118945)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the group-level network-sampling effects in main-text Figure 2
# (dialogue: 14.75 - 9.79 = 4.9643) and Figure 3 (unique resources: 1.50 -
# 2.68 = -1.1786), also reported in Table 1. The authors' primary p-values use
# two-sided 5% randomization inference; the anytime-valid regression uses the
# same alpha = 0.05 and HC1. Each of the 56 groups is one randomized unit, so
# eval_n = 1 is substantively appropriate here.
masterson_findings <- bind_rows(
  analyze_spec(
    masterson, dialogue ~ networked, "networked", "Dialogue",
    "Masterson (2024)", vcov_estimator = "HC1", alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas, eval_n = 1
  ),
  analyze_spec(
    masterson, unique_resources ~ networked, "networked", "Unique resources",
    "Masterson (2024)", vcov_estimator = "HC1", alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas, eval_n = 1
  )
)

write_csv(masterson_findings, here("tables", "apsr", "masterson.csv"))
