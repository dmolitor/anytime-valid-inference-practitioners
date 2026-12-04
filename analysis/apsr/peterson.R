suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(599551)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: every randomized news-exposure coefficient in main-text Table
# 2 (Experiment 1: 12 coefficients), Table 3 (Experiment 2: six), and Table 6
# (Experiment 3: three), for 21 findings total. Each model includes the exact
# party and pretreatment-bias adjustments in the official code. The published
# models use conventional lm() SEs and two-sided alpha = 0.05.
peterson_findings <- bind_rows(lapply(
  split(peterson, interaction(peterson$experiment, peterson$outcome, drop = TRUE)),
  function(data_panel) {
    data_panel <- droplevels(data_panel)
    experiment <- first(data_panel$experiment)
    formula <- if (experiment == "Experiment 1") {
      outcome_value ~ condition + partisan
    } else {
      # The official Experiment 2 and 3 models treat the seven-category
      # pretreatment outlet-bias rating as a factor, not a linear covariate.
      outcome_value ~ condition + partisan + factor(prior_bias)
    }
    terms <- grep(
      "^condition",
      colnames(model.matrix(formula, data_panel)),
      value = TRUE
    )
    outcome <- gsub("_", " ", first(data_panel$outcome))

    analyze_spec(
      data_panel,
      formula,
      terms,
      paste(experiment, outcome, sub("^condition", "", terms), sep = ": "),
      "Peterson and Kagalwala (2021)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(
  peterson_findings,
  here("tables", "apsr", "peterson.csv")
)
