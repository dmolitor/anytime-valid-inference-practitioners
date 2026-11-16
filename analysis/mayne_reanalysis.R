suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(358255)

# REVIEW TARGET: Study 2 between-subject panels in Figures 5 (voice) and 6
# (governability). The sample uses each respondent's first randomized vignette;
# models control for gender, age, and education. Governability is reversed as in
# the original script (10 - rating). Reported 95% CIs imply alpha = 0.05.
mayne_alpha <- 0.05
mayne_terms <- paste0(
  "condition",
  c(
    "Three-party centripetal", "Three-party centrifugal",
    "Five-party centripetal", "Five-party centrifugal"
  )
)
mayne_labels <- c(
  "Three-party centripetal", "Three-party centrifugal",
  "Five-party centripetal", "Five-party centrifugal"
)

mayne_findings <- bind_rows(
  analyze_spec(
    mayne,
    voice ~ condition + gender + age + education,
    mayne_terms,
    paste(mayne_labels, "on voice"),
    "Mayne and Singh (2026)",
    alpha = mayne_alpha,
    eval_n = 100
  ),
  analyze_spec(
    mayne,
    governability ~ condition + gender + age + education,
    mayne_terms,
    paste(mayne_labels, "on governability"),
    "Mayne and Singh (2026)",
    alpha = mayne_alpha,
    eval_n = 100
  )
)

write_csv(mayne_findings, here("tables", "mayne_findings.csv"))
