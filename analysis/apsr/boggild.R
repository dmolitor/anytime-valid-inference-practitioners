suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(636588)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Main-text Figure 2, Panels A-D. The paper plots condition
# means, while the regressions below estimate strategy frame minus issue frame:
# Panel A: Quantity round 1, 57.31 - 48.36 = 8.95 words (p = 0.001).
# Panel B: Quantity round 2, 36.01 - 30.60 = 5.41 words (p = 0.003).
# Panel C: Frequency round 1, 46.67% - 36.62% = 10.05 pp (p = 0.045).
# Panel D: Frequency round 2, 53.43% - 55.91% = -2.48 pp (p = 0.624).
# The official code uses Stata's equal-variance two-sample t test, equivalent to
# conventional OLS SEs, and two-sided alpha = 0.05.
boggild_panels <- list(
  "Panel A: Quantity transmission round 1" = filter(
    boggild,
    experiment == "Quantity",
    transmission_round == 1
  ),
  "Panel B: Quantity transmission round 2" = filter(
    boggild,
    experiment == "Quantity",
    transmission_round == 2
  ),
  "Panel C: Frequency transmission round 1" = filter(
    boggild,
    experiment == "Frequency",
    transmission_round == 1
  ),
  "Panel D: Frequency transmission round 2" = filter(
    boggild,
    experiment == "Frequency",
    transmission_round == 2
  )
)

boggild_findings <- bind_rows(lapply(
  names(boggild_panels),
  function(panel_name) {
    data_panel <- boggild_panels[[panel_name]]

    analyze_spec(
      data_panel,
      outcome ~ self_interest_frame,
      "self_interest_frame",
      paste(panel_name, "strategy frame minus issue frame", sep = ": "),
      "Boggild, Aaroe, and Petersen (2021)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  }
))

write_csv(
  boggild_findings,
  here("tables", "apsr", "boggild.csv")
)
