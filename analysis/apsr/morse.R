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

# REVIEW TARGET: Figures 2-3 (SI Tables A5 and A6) report the public-sample
# treatment effects on certainty, outrage, and punishment. Each model below
# jointly compares the applicatory, denial, and validity rhetoric conditions with control.
# The paper uses two-sided 5% inference and respondent-clustered SEs.
morse_alpha <- 0.05
morse_eval_n <- 50
morse_outcomes <- c("certainty", "outrage", "punishment")
morse_terms <- paste0("treatment", c("applicatory", "deny", "validity"))

morse_findings <- map_dfr(
  morse_outcomes,
  \(outcome) analyze_spec(
    morse,
    reformulate("treatment", response = outcome),
    morse_terms,
    paste(c("Applicatory", "Denial", "Validity"), "on", outcome),
    "Morse et al. (2026)",
    cluster = "respondent_id",
    alpha = morse_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = morse_eval_n
  )
)

write_csv(morse_findings, here("tables", "apsr", "morse.csv"))
