suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(646075)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 24 treatment effects in Figures 2A and 4A: Nationalist,
# Feminist, and LGBT identity frames versus control for each of four outcomes.
# Each regression includes all three mutually exclusive treatment indicators.
# The paper uses heteroskedasticity-robust OLS and conventional two-sided
# alpha = 0.05; HC1 reproduces Stata's `reg ..., robust` standard errors.
#
# EXACT PAPER CHECK:
# - Figure 2A: Supplementary Material Table C.1, columns 1, 3, 5, and 7
#   (Effectiveness, Goals, Support, and BLM Support Index, respectively). These
#   are the four unadjusted specifications; the even-numbered columns add
#   covariates and are not the estimates plotted in Figure 2A.
# - Figure 4A: Supplementary Material Table C.6, columns 3, 5, and 7 give Ask
#   for Support, Mentions Disparities, and Mentions Police. Table C.6 column 1
#   instead uses actual message completion (`compliance`), whereas Figure 4A
#   and the authors' Figure 4A code use willingness to write (`messageR`). Thus,
#   compare the first three effects directly with "Message Written" in Figure
#   4A. Table C.1 is on supplement p. 7 and Table C.6 is on supplement p. 13.
#
# IMPORTANT: DO NOT compare the Figure 4A Message Written coefficients with
# Table C.6 column 1. The authors used different outcomes despite the similar
# labels. In treatment order Nationalist, Feminist, and LGBT, Figure 4A's
# `messageR` coefficients are 0.023, -0.017, and 0.002; Table C.6's `compliance`
# coefficients are -0.003, -0.008, and 0.011. Both sets exactly reproduce the
# corresponding official Stata code, but only `messageR` generated Figure 4A.
bonilla_2020_outcomes <- c(
  blm_support = "Figure 2A, Support",
  blm_effectiveness = "Figure 2A, Effectiveness",
  blm_goals = "Figure 2A, Goals",
  blm_support_index = "Figure 2A, BLM Support Index",
  message_written = "Figure 4A, Message Written",
  ask_for_support = "Figure 4A, Ask for Support",
  mention_disparities = "Figure 4A, Mention Disparities",
  mention_police = "Figure 4A, Mention Police"
)

bonilla_2020_findings <- bind_rows(lapply(
  names(bonilla_2020_outcomes),
  function(outcome) {
    data_outcome <- filter(bonilla_2020, .data$outcome == .env$outcome)
    terms <- grep(
      "^treatment",
      colnames(model.matrix(outcome_value ~ treatment, data_outcome)),
      value = TRUE
    )
    analyze_spec(
      data_outcome,
      outcome_value ~ treatment,
      terms,
      paste(
        bonilla_2020_outcomes[[outcome]],
        sub("^treatment", "", terms),
        sep = ": "
      ),
      "Bonilla and Tillery (2020)",
      vcov_estimator = "HC1",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(bonilla_2020_findings, here("tables", "apsr", "bonilla_2020.csv"))
