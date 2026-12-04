suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(774642)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: every coefficient in main-text Figure 2: the six unadjusted
# expert-information effects on expert accuracy and policy congruence for
# needle exchange, a GMO ban, and rent control. See appendix Tables A8 and A9,
# Columns 1, 3, and 5, respectively. The official lm() models use
# conventional OLS SEs and two-sided alpha = 0.05.
lee_2022_findings <- bind_rows(lapply(
  split(lee_2022, lee_2022$issue),
  function(data_issue) {
    bind_rows(lapply(
      names(c(
        expert_accuracy = "Belief about experts",
        policy_congruence = "Policy preference"
      )),
      function(outcome) {
        outcome_label <- recode(
          outcome,
          expert_accuracy = "Belief about experts",
          policy_congruence = "Policy preference"
        )
        analyze_spec(
          data_issue,
          reformulate("treated", outcome),
          "treated",
          paste(first(data_issue$issue), outcome_label, sep = ": "),
          "Lee (2022)",
          vcov_estimator = NULL,
          alpha = 0.05,
          counterfactual_alphas = counterfactual_alphas,
          eval_n = 25
        )
      }
    ))
  }
))

write_csv(
  lee_2022_findings,
  here("tables", "apsr", "lee_2022.csv")
)
