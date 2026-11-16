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
set.seed(626515)

# REVIEW TARGET: the seven unadjusted primary endline-index effects in the main
# treatment-effects figure (the exact regressions are produced by
# 09_regressions_main.R in the replication archive). Models include library
# strata and classroom-clustered SEs.
# Reported 95% CIs imply two-sided alpha = 0.05.
amar_alpha <- 0.05

# With 583 randomized village clusters, ten clusters per look provides useful
# resolution without making the seven-outcome reanalysis unnecessarily slow.
amar_eval_n <- 10
amar_outcomes <- c(
  "awareness", "accuracy_discernment", "sharing_discernment",
  "health_preferences", "source_discernment", "engagement_attitude",
  "engagement_behavior"
)

amar_findings <- map_dfr(
  amar_outcomes,
  \(outcome) analyze_spec(
    amar,
    reformulate(c("treatment", "library"), response = outcome),
    "treatment",
    paste("Media literacy on", outcome),
    "Amar et al. (2026)",
    cluster = "classroom",
    alpha = amar_alpha,
    eval_n = amar_eval_n
  )
)

write_csv(amar_findings, here("tables", "amar_findings.csv"))
