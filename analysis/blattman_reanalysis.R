suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(purrr)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(522494)

# REVIEW TARGET: Table 3's six ATEs for legitimacy and governance. Compare the
# treatment coefficient in each weighted, block-adjusted model with the ATE
# column. The paper emphasizes randomization-inference p-values; this first pass
# uses the corresponding regression with HC1 inference for sequential analysis.
# We use two-sided alpha = 0.05, matching the table's 95% intervals.
blattman_alpha <- 0.05
blattman_outcomes <- c(
  "state_legitimacy", "state_actor_legitimacy", "combined_legitimacy",
  "governance_difference", "mayor_governance", "combined_governance"
)
blattman_controls <- c(
  "baseline_presence", "baseline_governance", "baseline_insecurity",
  "baseline_crime", "block"
)

blattman_findings <- map_dfr(
  blattman_outcomes,
  \(outcome) analyze_spec(
    blattman,
    reformulate(c("treatment", blattman_controls), response = outcome),
    "treatment",
    paste("State-building treatment on", outcome),
    "Blattman et al. (2026)",
    weights = "weight",
    alpha = blattman_alpha,
    eval_n = 4
  )
)

write_csv(blattman_findings, here("tables", "blattman_findings.csv"))
