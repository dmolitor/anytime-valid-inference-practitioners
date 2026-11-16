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
set.seed(447159)

# REVIEW TARGET: these are deliberately selected headline outcomes from the
# treatment-effect families in Figures 2-7 (foreign policy, participation, and
# issue importance), estimated separately in Studies 1 and 2. Compare exact
# component models with Appendix C.16-C.23 and D.43-D.45.
# Reported 95% CIs imply two-sided alpha = 0.05.
durso_alpha <- 0.05
durso_outcomes <- c("foreign_policy", "participation", "issue_importance")

durso_findings <- map_dfr(
  levels(durso$study),
  \(study_name) map_dfr(
    durso_outcomes,
    \(outcome) analyze_spec(
      filter(durso, study == study_name),
      reformulate("categorization_threat", response = outcome),
      "categorization_threat",
      paste(study_name, "categorization threat on", outcome),
      "Durso et al. (2026)",
      alpha = durso_alpha,
      eval_n = 25
    )
  )
)

write_csv(durso_findings, here("tables", "durso_findings.csv"))
