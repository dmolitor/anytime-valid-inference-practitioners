suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(479161)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 1 Figures 1--4 and Appendix Tables SM2, SM4, SM6,
# and SM8. Each table reports nine AMCEs from a conjoint regression containing
# all five randomized attributes, with standard errors clustered by respondent.
#
# REVIEW TARGET: Study 2 Figures 5--8 and Appendix Tables SM10, SM12, SM14,
# and SM16. Each table reports four covariate-adjusted between-subject ITTs from
# the first randomized vignette and four within-subject ITTs from a separate
# respondent-fixed-effects model. The within-subject SEs cluster by respondent.
# These are distinct estimators and are never pooled here. All tables report
# 95% CIs, so every reanalysis uses two-sided alpha = 0.05.
mayne_alpha <- 0.05
mayne_eval_n <- 100
mayne_study <- "Mayne and Singh (2026)"

conjoint_terms <- c(
  "party_supportDemocrats only",
  "party_supportRepublicans only",
  "number_partiesThree",
  "number_partiesFive",
  "ideological_representationFlat",
  "ideological_representationBipolar",
  "ballot_structureRank candidates",
  "district_magnitudeThree",
  "district_magnitudeFive"
)
conjoint_labels <- c(
  "Democrats only",
  "Republicans only",
  "Three parties",
  "Five parties",
  "Flat ideological representation",
  "Bipolar ideological representation",
  "Rank candidates",
  "District magnitude of three",
  "District magnitude of five"
)
conjoint_outcomes <- c(
  voice = "Voice",
  governability = "Governability",
  responsiveness = "Responsiveness",
  overall_preference = "Overall preference"
)
conjoint_tables <- c(
  voice = "SM2",
  governability = "SM4",
  responsiveness = "SM6",
  overall_preference = "SM8"
)
conjoint_formula <- reformulate(c(
  "party_support",
  "number_parties",
  "ideological_representation",
  "ballot_structure",
  "district_magnitude"
))

mayne_conjoint_findings <- bind_rows(lapply(
  names(conjoint_outcomes),
  function(outcome) {
    analyze_spec(
      mayne_conjoint,
      update(conjoint_formula, paste(outcome, "~ .")),
      conjoint_terms,
      paste0(
        "Table ", conjoint_tables[[outcome]], ": ", conjoint_labels,
        " on ", conjoint_outcomes[[outcome]]
      ),
      mayne_study,
      cluster = "respondent_id",
      alpha = mayne_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = mayne_eval_n
    )
  }
))

vignette_terms <- paste0(
  "condition",
  c(
    "Three-party centripetal",
    "Three-party centrifugal",
    "Five-party centripetal",
    "Five-party centrifugal"
  )
)
vignette_labels <- c(
  "Three-party centripetal",
  "Three-party centrifugal",
  "Five-party centripetal",
  "Five-party centrifugal"
)
vignette_outcomes <- c(
  voice = "Voice",
  governability = "Governability",
  responsiveness = "Responsiveness",
  overall_preference = "Overall preference"
)
vignette_tables <- c(
  voice = "SM10",
  governability = "SM12",
  responsiveness = "SM14",
  overall_preference = "SM16"
)

mayne_between <- mayne |>
  filter(vignette_order == 1)

mayne_between_findings <- bind_rows(lapply(
  names(vignette_outcomes),
  function(outcome) {
    analyze_spec(
      mayne_between,
      reformulate(
        c("condition", "gender", "age", "education"),
        response = outcome
      ),
      vignette_terms,
      paste0(
        "Table ", vignette_tables[[outcome]], " between-subject: ",
        vignette_labels, " on ", vignette_outcomes[[outcome]]
      ),
      mayne_study,
      vcov_estimator = NULL,
      alpha = mayne_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = mayne_eval_n
    )
  }
))

# Demeaning gives the same coefficients and clustered covariance matrix as the
# authors' respondent-fixed-effects model while avoiding thousands of explicit
# respondent indicators at every sequential look.
within_treatments <- c(
  "three_party_centripetal",
  "three_party_centrifugal",
  "five_party_centripetal",
  "five_party_centrifugal"
)
mayne_within <- mayne |>
  mutate(
    three_party_centripetal = as.numeric(
      condition == "Three-party centripetal"
    ),
    three_party_centrifugal = as.numeric(
      condition == "Three-party centrifugal"
    ),
    five_party_centripetal = as.numeric(
      condition == "Five-party centripetal"
    ),
    five_party_centrifugal = as.numeric(
      condition == "Five-party centrifugal"
    )
  ) |>
  group_by(respondent_id) |>
  filter(n() > 1) |>
  mutate(
    across(
      c(all_of(names(vignette_outcomes)), all_of(within_treatments)),
      ~ .x - mean(.x),
      .names = "{.col}_within"
    )
  ) |>
  ungroup()
within_terms <- paste0(within_treatments, "_within")

mayne_within_findings <- bind_rows(lapply(
  names(vignette_outcomes),
  function(outcome) {
    analyze_spec(
      mayne_within,
      reformulate(
        within_terms,
        response = paste0(outcome, "_within"),
        intercept = FALSE
      ),
      within_terms,
      paste0(
        "Table ", vignette_tables[[outcome]], " within-subject: ",
        vignette_labels, " on ", vignette_outcomes[[outcome]]
      ),
      mayne_study,
      cluster = "respondent_id",
      alpha = mayne_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = mayne_eval_n
    )
  }
))

mayne_findings <- bind_rows(
  mayne_conjoint_findings,
  mayne_between_findings,
  mayne_within_findings
)

write_csv(mayne_findings, here("tables", "apsr", "mayne.csv"))
