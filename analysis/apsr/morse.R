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
set.seed(278529)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figures 2-3 and Appendix Tables A5-A6. Table A5 reports the
# public-sample effects on certainty and outrage from outcome ~ treatment_expand.
# Table A6 reports effects on the principal-components punishment index from
# punishment ~ treatment_expand + regime_type + past_behavior. In each table,
# inspect the Applicability Challenge, Denial, and Validity Challenge rows. The
# paper uses two-sided 5% inference and respondent-clustered standard errors.
morse_alpha <- 0.05
morse_eval_n <- 50
morse_outcomes <- c("certainty", "outrage")
morse_terms <- paste0(
  "treatment_expand",
  c("applicatory", "deny", "validity")
)

morse_findings <- bind_rows(
  map_dfr(
    morse_outcomes,
    \(outcome) analyze_spec(
      morse,
      reformulate("treatment_expand", response = outcome),
      morse_terms,
      paste(c("Applicatory", "Denial", "Validity"), "on", outcome),
      "Morse et al. (2026)",
      cluster = "respondent_id",
      alpha = morse_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = morse_eval_n
    )
  ),
  analyze_spec(
    morse,
    punishment ~ treatment_expand + regime_type + past_behavior,
    morse_terms,
    paste(c("Applicatory", "Denial", "Validity"), "on punishment"),
    "Morse et al. (2026)",
    cluster = "respondent_id",
    alpha = morse_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = morse_eval_n
  )
)

write_csv(morse_findings, here("tables", "apsr", "morse.csv"))
