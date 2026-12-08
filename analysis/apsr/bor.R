suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(91227)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 5, Appendix Table E1, columns (1)--(3). These are all
# six randomized online/offline and public/private context effects on the three
# primary vignette ratings. The respondent and message fixed effects reproduce
# the authors' felm specifications. Table E1 uses two-sided p-value stars, so
# the reanalysis uses alpha = 0.05. Respondents, rather than their four ratings,
# enter the sequential sample together; the original table uses IID SEs.
bor_alpha <- 0.05
bor_eval_n <- 50
bor_outcomes <- c(
  offensiveness = "offensiveness",
  inappropriateness = "inappropriateness",
  rarity = "rarity"
)

bor_findings <- bind_rows(lapply(
  names(bor_outcomes),
  \(outcome) analyze_spec(
    bor,
    reformulate(
      c(
        "online_context",
        "public_context",
        "factor(respondent_id)",
        "factor(message)"
      ),
      response = outcome
    ),
    c("online_context", "public_context"),
    c(
      paste0("Table E1: Online context on ", bor_outcomes[[outcome]]),
      paste0("Table E1: Public context on ", bor_outcomes[[outcome]])
    ),
    "Bor and Petersen (2022)",
    order_cluster = "respondent_id",
    vcov_estimator = NULL,
    alpha = bor_alpha,
    counterfactual_alphas = counterfactual_alphas,
    g_n = nrow(bor),
    eval_n = bor_eval_n
  )
))

write_csv(bor_findings, here("tables", "apsr", "bor.csv"))
