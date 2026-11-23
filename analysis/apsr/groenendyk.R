suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(67283)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
groenendyk_eval_n <- 25

# REVIEW TARGET: Study 3, Figure 3 (right panel) and Appendix Table S 4.2
# (None of the Above Included, OLS column).
# The paper reports conventional two-sided 5% tests, so alpha = 0.05.
groenendyk_findings <- analyze_spec(
  groenendyk,
  participated ~ conflict_avoidant * treatment,
  c(
    "conflict_avoidant", "treatmentContentious", "treatmentRespect",
    "conflict_avoidant:treatmentContentious",
    "conflict_avoidant:treatmentRespect"
  ),
  c(
    "Conflict avoidance in control condition",
    "Contentious label among non-avoiders",
    "Respect label among non-avoiders",
    "Conflict avoidance x contentious label",
    "Conflict avoidance x respect label"
  ),
  "Groenendyk et al. (2025)",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = groenendyk_eval_n
)

write_csv(groenendyk_findings, here("tables", "apsr", "groenendyk.csv"))
