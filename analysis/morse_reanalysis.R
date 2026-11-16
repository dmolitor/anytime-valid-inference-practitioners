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
set.seed(977840)

# REVIEW TARGET: Figures 2-3 report the public-sample treatment effects on
# certainty, outrage, and punishment. Each model below jointly compares the
# applicatory, denial, and validity rhetoric conditions with control.
# The paper uses two-sided 5% inference and respondent-clustered SEs.
morse_alpha <- 0.05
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
    eval_n = 50
  )
)

write_csv(morse_findings, here("tables", "morse_findings.csv"))
