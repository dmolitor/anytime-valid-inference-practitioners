suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(32745)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the estimated ATE row across all four outcome columns in
# main-text Tables 6 (skin tone) and 7 (language). The tabled estimates are the
# differences in covariate-residualized outcomes (`obs_test_stat` in the authors'
# code), not the raw differences in means stored as `est_ATE`. In outcome order
# below, Table 6 gives .028, .004, -.017, -.006; Table 7 gives -.028, -.041,
# -.038, .001. We reproduce the authors' residualization exactly, then express
# each comparison as a regression on the randomized treatment. The corresponding
# anytime-valid tests use two-sided alpha = 0.05.
rivera_burgos_outcomes <- c(
  federal_aid = "Federal aid",
  statehood = "Statehood",
  puerto_rican_vote = "Puerto Rican vote",
  trump_approval = "Trump approval"
)

rivera_burgos_covariates <- c(
  "age",
  "female",
  "education",
  "white",
  "south",
  "republican",
  "trump_support",
  "income",
  "knows_puerto_rican_citizenship",
  "believes_english_spoken_in_puerto_rico",
  "republican_missing",
  "trump_support_missing",
  "income_missing",
  "citizenship_knowledge_missing",
  "language_knowledge_missing"
)

analyze_rivera_burgos <- function(outcome, treatment, treatment_label) {
  outcome_residualized <- residuals(
    lm(
      reformulate(rivera_burgos_covariates, response = outcome),
      data = rivera_burgos
    )
  )
  data_outcome <- rivera_burgos |>
    mutate(outcome_residualized = outcome_residualized)

  analyze_spec(
    data_outcome,
    reformulate(treatment, "outcome_residualized"),
    treatment,
    paste(rivera_burgos_outcomes[[outcome]], treatment_label),
    "Rivera-Burgos (2023)",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
}

# Preserve the paper's display order: Table 6's four skin-tone estimates,
# followed by Table 7's four language estimates.
rivera_burgos_findings <- bind_rows(
  lapply(
    names(rivera_burgos_outcomes),
    \(outcome) analyze_rivera_burgos(
      outcome,
      "dark_skin",
      "Dark-skin profile"
    )
  ),
  lapply(
    names(rivera_burgos_outcomes),
    \(outcome) analyze_rivera_burgos(
      outcome,
      "spanish_language",
      "Spanish-language profile"
    )
  )
)

write_csv(
  rivera_burgos_findings,
  here("tables", "apsr", "rivera_burgos.csv")
)
