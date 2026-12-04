suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(913354)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET 1 (STUDY 1): main-text Table 2's two unadjusted models (all
# five treatment rows in the Acceptability and Donation columns). The exact
# fixed-sample values appear in Supplementary Table 11's unadjusted columns.
# Following the authors' replication code, this excludes the Study 2
# prior-elicitation arms (arms 2 and 4) and all respondents whose acceptability
# response is coded 88 (missing), including from the donation regression.
treatment_terms <- c(
  "study_information",
  "vague_orders",
  "high_cost",
  "low_education",
  "no_covariates"
)
treatment_labels <- c(
  "Study",
  "Vague orders",
  "High cost",
  "Low education",
  "No covariates"
)

outcome_labels <- c(acceptability = "Acceptability", donation = "Donation")

study_1 <- filter(
  carlin,
  experiment == "Study 1",
  !is.na(acceptability)
)

carlin_study1_findings <- bind_rows(lapply(
  names(outcome_labels),
  function(outcome) {
    analyze_spec(
      study_1,
      reformulate(treatment_terms, outcome),
      treatment_terms,
      paste("Study 1", outcome_labels[[outcome]], treatment_labels, sep = ": "),
      "Carlin et al. (2022)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

# REVIEW TARGET 2 (STUDY 2): all three coefficients in both unadjusted models
# in main-text Table 4: Study, Prior above 30%, and Study x Prior above 30%, for
# Acceptability and Donation. The exact fixed-sample values also appear in
# Supplementary Table 12's unadjusted columns. The authors use conventional OLS
# SEs and report two-sided p-value thresholds, so alpha = 0.05.
# NOTE: main-text Table 4 prints the Donation coefficient on Prior above 30% as
# -0.12. The authors' replication command and data, as well as Supplementary
# Table 12, produce +0.12. This script follows that reproducible specification.
study_2 <- filter(
  carlin,
  experiment == "Study 2",
  !is.na(acceptability)
)
study2_terms <- c(
  "information",
  "prior_above_30",
  "information:prior_above_30"
)
study2_labels <- c(
  "Study",
  "Prior above 30%",
  "Study x prior above 30%"
)

carlin_study2_findings <- bind_rows(lapply(
  names(outcome_labels),
  function(outcome) {
    analyze_spec(
      study_2,
      reformulate("information * prior_above_30", outcome),
      study2_terms,
      paste("Study 2", outcome_labels[[outcome]], study2_labels, sep = ": "),
      "Carlin et al. (2022)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

# REVIEW TARGET 3 (STUDY 3): the unadjusted Learning the Rate coefficient in
# main-text Table 5, column 1. The published model uses conventional OLS SEs
# and two-sided alpha = 0.05.
carlin_study3_findings <-
  analyze_spec(
    filter(carlin, experiment == "Study 3"),
    expected_use ~ learning_treatment,
    "learning_treatment",
    "Expected use of tutela: learned noncompliance rate",
    "Carlin et al. (2022)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )

carlin_findings <- bind_rows(
  carlin_study1_findings,
  carlin_study2_findings,
  carlin_study3_findings
)

write_csv(
  carlin_findings,
  here("tables", "apsr", "carlin.csv")
)
