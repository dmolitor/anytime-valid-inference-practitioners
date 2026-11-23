suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(479500)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 18 AMCEs in main-text Table 4. Read the six randomized
# attribute rows (Documents through Male Owner) across columns 1--3 (Attempt,
# Successful, and Recommend). Rounded to three decimals, the column vectors are
# (-.045,.015,-.017,-.012,.007,.007), (-.043,.024,-.014,.001,.008,.004), and
# (.029,.011,-.009,.029,-.006,.009). The author code uses Stata robust (HC1)
# OLS and conventional two-sided alpha = 0.05.
land_outcomes <- c(
  attempt_land_take = "Attempt to take land",
  successful_land_take = "Successfully take land",
  recommend_land_take = "Recommend taking land"
)
land_terms <- c(
  "documents", "permission", "local_demographics", "help", "married",
  "male_owner"
)

ferree_findings <- bind_rows(lapply(
  names(land_outcomes),
  \(outcome) analyze_spec(
    ferree,
    reformulate(land_terms, outcome),
    land_terms,
    paste(land_outcomes[[outcome]], land_terms, sep = ": "),
    "Ferree et al. (2023)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))

write_csv(
  ferree_findings,
  here("tables", "apsr", "ferree.csv")
)
