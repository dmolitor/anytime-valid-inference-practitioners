suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(97349)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: experimental treatment estimates in Table 4
# (replication do-file lines 142-143). The paper uses two-sided alpha = 0.05.
peisakhin_terms <- c(
  "empathy_appeal", "authority_appeal", "morality_appeal",
  "other_ethnicity", "empathy_other_ethnicity",
  "authority_other_ethnicity", "morality_other_ethnicity"
)
peisakhin_outcomes <- c(
  accepted_list = "Accepted hosting list",
  hosted_displaced = "Hosted displaced people"
)
peisakhin_eval_n <- 25
peisakhin_findings <- bind_rows(lapply(
  names(peisakhin_outcomes),
  \(outcome) analyze_spec(
    peisakhin,
    reformulate(c(peisakhin_terms, "enumerator", "village"), outcome),
    peisakhin_terms,
    paste(peisakhin_outcomes[[outcome]], peisakhin_terms, sep = ": "),
    "Peisakhin et al. (2025)",
    cluster = "village",
    order_cluster = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = peisakhin_eval_n
  )
))

write_csv(peisakhin_findings, here("tables", "apsr", "peisakhin.csv"))
