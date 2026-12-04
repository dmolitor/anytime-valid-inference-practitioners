suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(942634)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the homogeneous-versus-mixed effects in Figure 4, panel B,
# and all four rows of Figure 5. Exact estimates (SEs) are in Supplementary
# Tables A6f and A6h-A6k, column 1: 4.52 (1.46), 0.09 (0.04), 0.05 (0.04),
# 0.06 (0.05), and 0.13 (0.05), in the outcome order below. The authors use
# lm_robust's HC2 standard errors and 95% confidence intervals.
hobolt_outcomes <- c(
  "affective_polarization_change",
  "positive_partisanship_change",
  "positive_traits_change",
  "negative_partisanship_change",
  "negative_traits_change"
)
hobolt_labels <- c(
  "Affective polarization",
  "Positive partisanship",
  "Positive in-group traits",
  "Negative partisanship",
  "Negative out-group traits"
)

hobolt_findings <- bind_rows(lapply(
  seq_along(hobolt_outcomes),
  \(i) analyze_spec(
    hobolt,
    reformulate(c("composition", "affect_treatment"), hobolt_outcomes[[i]]),
    "compositionHomogeneous group",
    hobolt_labels[[i]],
    "Hobolt, Lawall, and Tilley (2024)",
    order_cluster = "session",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 5
  )
))

write_csv(hobolt_findings, here("tables", "apsr", "hobolt.csv"))
