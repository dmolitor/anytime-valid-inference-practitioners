suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(192957)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

controls <- c(
  "party_id", "age", "female", "college", "employed", "income", "white",
  "ideology", "factor(experiment)"
)

# REVIEW TARGET: Figure 3 and Supplementary Table S21. These are the pooled
# covariate-adjusted ITT first-stage and reduced-form estimates for the political-
# corruption and placebo experiments. The outer intervals and conventional
# inference use two-sided alpha = 0.05.
peyton_findings <- bind_rows(lapply(
  split(peyton, interaction(peyton$study_group, peyton$outcome, drop = TRUE)),
  function(data_panel) {
    group <- first(data_panel$study_group)
    outcome <- first(data_panel$outcome)
    analyze_spec(
      data_panel,
      reformulate(c("treatment", controls), response = "outcome_value"),
      "treatment",
      paste(group, gsub("_", " ", outcome), sep = ": "),
      "Peyton (2020)",
      weights = "weight",
      vcov_estimator = "HC2",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(peyton_findings, here("tables", "apsr", "peyton.csv"))
