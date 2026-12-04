suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  library(tidyr)
  suppressMessages({ load_all() })
})
set.seed(472431)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all eight racial-group-consciousness slopes in main-text
# Figures 4 (Contribution experiment) and 5 (Time experiment), reported in full
# in Appendix Tables A4 and A5. Reading each figure left-to-right by support and
# behavior, the estimates are 7.9642, 2.6099, 5.0337, -1.8891 (Figure 4) and
# 7.2423, 2.9893, 5.1386, 1.1256 (Figure 5). The authors use ordinary lm(), and
# the figures use 95% CIs, so the matching specification is IID with alpha=.05.
smith_specs <- expand_grid(
  experiment = c("Contribution", "Time"),
  organization = c("Black organization", "Race-neutral organization"),
  outcome = c("support", "behavioral_outcome")
)

smith_findings <- bind_rows(lapply(
  seq_len(nrow(smith_specs)),
  \(i) {
    experiment_i <- smith_specs$experiment[[i]]
    organization_i <- smith_specs$organization[[i]]
    outcome_i <- smith_specs$outcome[[i]]
    data_i <- filter(
      smith,
      experiment == experiment_i,
      organization == organization_i
    )
    analyze_spec(
      data_i,
      reformulate(
        c(
          "racial_group_consciousness",
          if (experiment_i == "Contribution") "platform"
        ),
        outcome_i
      ),
      "racial_group_consciousness",
      paste(experiment_i, organization_i, outcome_i, sep = ": "),
      "Smith et al. (2024)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  }
))

write_csv(smith_findings, here("tables", "apsr", "smith.csv"))
