suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(718250)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
heinzel_eval_n <- 10

# REVIEW TARGET: Figure 4 and the corresponding main-effect regressions at
# Supplemental Table A17. Two-sided alpha = 0.05.
heinzel_terms <- c(
  "us_board", "condi_high", "amount_high", "envisoc_yes", "gender_yes",
  "cpia_high", "mic", "macro"
)
heinzel_outcomes <- c(approval = "Approval", impact = "Expected impact")

heinzel_findings <- bind_rows(lapply(
  names(heinzel_outcomes),
  \(outcome) analyze_spec(
    heinzel,
    reformulate(heinzel_terms, outcome),
    heinzel_terms,
    paste(heinzel_outcomes[[outcome]], heinzel_terms, sep = ": "),
    "Heinzel et al. (2025)",
    cluster = "respondent_id",
    weights = "weights_final",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = heinzel_eval_n
  )
))

write_csv(heinzel_findings, here("tables", "apsr", "heinzel.csv"))
