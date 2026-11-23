suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(455638)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
anoll_eval_n <- 50

# REVIEW TARGET: the pooled experiment models in the main experiment table
# (also plotted by party in the experiment figure). The paper uses two-sided
# 5% tests for its primary threshold, so alpha = 0.05.
anoll_findings <- analyze_spec(
  anoll,
  diverse_book ~ treatment * party,
  c(
    "treatmentblm", "treatmentpolitical",
    "treatmentblm:partyDemocrats", "treatmentpolitical:partyDemocrats",
    "treatmentblm:partyRepublicans", "treatmentpolitical:partyRepublicans"
  ),
  c(
    "BLM prime among independents", "Political prime among independents",
    "BLM x Democrat", "Political x Democrat",
    "BLM x Republican", "Political x Republican"
  ),
  "Anoll et al. (2025)",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = anoll_eval_n
)

write_csv(anoll_findings, here("tables", "apsr", "anoll.csv"))
