suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(564257)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 3, columns 2 and 4: the fully specified proposal and
# demand models. The co-partisan/politician-counterpart estimates (SEs) are
# 84.98 (17.61) and -110.60 (17.70) in column 2, and -74.75 (17.09) and 96.68
# (17.18) in column 4. The official lm() models use conventional OLS SEs,
# country fixed effects, the proposed-first control, and two-sided alpha = 0.05.
sheffer_findings <- bind_rows(lapply(
  names(c(proposal = "Proposal", demand = "Demand")),
  \(outcome) analyze_spec(
    sheffer,
    reformulate(
      c("copartisan", "politician_counterpart", "proposed_first", "country"),
      outcome
    ),
    c("copartisan", "politician_counterpart"),
    paste(
      c(proposal = "Proposal", demand = "Demand")[[outcome]],
      c("Co-partisan counterpart", "Politician counterpart"),
      sep = ": "
    ),
    "Sheffer et al. (2023)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(
  sheffer_findings,
  here("tables", "apsr", "sheffer.csv")
)
