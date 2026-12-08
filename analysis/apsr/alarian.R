suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(181762)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
alarian_eval_n <- 50

# REVIEW TARGET: every treatment effect underlying Figure 2. Verify the pooled,
# Florida, and U.S. estimates against the unadjusted specifications in columns
# 1--4 of Supplemental Tables D.1, D.2, and D.3, respectively. Following the
# authors' code, even these unadjusted models use the covariate-complete sample
# and HC2 standard errors. The 95% intervals imply two-sided alpha = .05.
alarian_outcomes <- c(
  us_local_elections = "U.S. local elections",
  own_local_elections = "Own local elections",
  ballot_access = "Ballot access",
  requested_information = "Requested information"
)
alarian_findings <- bind_rows(lapply(
  levels(alarian$study),
  \(study_name) bind_rows(lapply(
    names(alarian_outcomes),
    \(outcome) analyze_spec(
      filter(
        alarian,
        study == study_name,
        complete_covariates
      ),
      reformulate("treatment", outcome),
      c("treatmentCopartisan", "treatmentCounterpartisan"),
      paste(
        study_name, alarian_outcomes[[outcome]],
        c("copartisan", "counterpartisan"), sep = ": "
      ),
      "Alarian and Zonszein (2025)",
      vcov_estimator = "HC2",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = alarian_eval_n
    )
  ))
))

write_csv(alarian_findings, here("tables", "apsr", "alarian.csv"))
