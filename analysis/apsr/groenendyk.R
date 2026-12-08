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

# REVIEW TARGET: Study 3, Figure 3 (right panel) and Appendix Table SI 4.2.
# Inspect every nonconstant coefficient in the first OLS column (Model 2), which
# includes "None of the Above" as nonparticipation and preserves the randomized
# sample (N = 593). The authors use Stata's unadjusted reg command, so the
# reported standard errors are iid. Tests are two-sided at alpha = 0.05.
groenendyk_terms <- c(
  "conflict_avoidant", "treatmentContentious", "treatmentRespect",
  "conflict_avoidant:treatmentContentious",
  "conflict_avoidant:treatmentRespect"
)
groenendyk_labels <- c(
  "Conflict Avoidance", "Contentious Treatment", "Respectful Treatment",
  "Conflict Avoidant x Contentious", "Conflict Avoidant x Respectful"
)

groenendyk_findings <- analyze_spec(
  groenendyk,
  participated ~ conflict_avoidant * treatment,
  groenendyk_terms,
  groenendyk_labels,
  "Groenendyk et al. (2025)",
  vcov_estimator = NULL,
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = groenendyk_eval_n
) |>
  arrange(match(finding, groenendyk_labels))

write_csv(groenendyk_findings, here("tables", "apsr", "groenendyk.csv"))
