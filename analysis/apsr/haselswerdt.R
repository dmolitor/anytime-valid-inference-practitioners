suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(729625)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the simple H4 interaction model immediately below Figure 1
# for Medicare and immediately below Figure 3 for student debt. These models
# jointly estimate the randomized carveout effect and whether it differs for
# the affected cohort. The paper's tests are two-sided at alpha = 0.05.
haselswerdt_findings <- bind_rows(lapply(
  split(haselswerdt, haselswerdt$study),
  function(data_panel) {
    study <- first(data_panel$study)
    analyze_spec(
      data_panel,
      policy_approval ~ carveout * affected_cohort,
      c("carveout", "carveout:affected_cohort"),
      c(paste(study, "carveout"), paste(study, "carveout x affected cohort")),
      "Haselswerdt (2020)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(haselswerdt_findings, here("tables", "apsr", "haselswerdt.csv"))
