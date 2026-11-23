suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(471596)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET 1 (STUDY 1): every minority-protester coefficient plotted in
# main-text Figure 3; Supplementary Table A14 is the exact tabular reference.
# This is 27 findings: three outcomes x three tactics x one Black-versus-White
# contrast in the US or two (Ethiopian/Arab-versus-White) contrasts in Israel.
# The official lm_robust() models use survey weights and HC2 SEs. Figure 3 uses
# 95% CIs, so the matching anytime-valid threshold is two-sided alpha = 0.05.
manekin_study1_findings <- bind_rows(lapply(
  split(manekin, interaction(manekin$country, manekin$tactic, drop = TRUE)),
  function(data_panel) {
    data_panel <- droplevels(data_panel)
    identity_terms <- if (first(data_panel$country) == "United States") {
      "protester_identityBlack"
    } else {
      c("protester_identityEthiopian", "protester_identityArab")
    }

    outcome_labels <- c(
        perceived_violence = "Perceived degree of violence",
        recalled_violence = "Recall of violence",
        police_action = "Police action required"
      )
    bind_rows(lapply(
      names(outcome_labels),
      function(outcome) {
        analyze_spec(
          data_panel,
          reformulate("protester_identity", outcome),
          identity_terms,
          paste(
            first(data_panel$country),
            first(data_panel$tactic),
            outcome_labels[[outcome]],
            sub("protester_identity", "", identity_terms),
            sep = ": "
          ),
          "Manekin and Mitts (2022)",
          weights = "weight",
          vcov_estimator = "HC2",
          alpha = 0.05,
          counterfactual_alphas = counterfactual_alphas,
          eval_n = 50
        )
      }
    ))
  }
))

# REVIEW TARGET 2 (STUDY 2): every randomized treatment coefficient in
# main-text Table 2, Panels A (US) and B (Israel). The three columns are
# Perceived degree of violence, Recall violence, and Police action required.
# Within each column, compare the fixed-sample output below directly with the
# Black/Ethiopian/Arab protesters, Minority group goal, and Commitment to
# nonviolence rows. The published models are unweighted OLS with conventional
# standard errors. The paper reports p-value thresholds including p < 0.05, so
# the matching anytime-valid threshold is two-sided alpha = 0.05.
study2_outcome_labels <- c(
  perceived_violence = "Perceived degree of violence",
  recalled_violence = "Recall of violence",
  police_action = "Police action required"
)

manekin_study2_findings <- bind_rows(lapply(
  split(manekin_study2, manekin_study2$country),
  function(data_country) {
    data_country <- droplevels(data_country)
    identity_terms <- if (first(data_country$country) == "United States") {
      "protester_identityBlack"
    } else {
      c("protester_identityEthiopian", "protester_identityArab")
    }
    treatment_terms <- c(
      identity_terms,
      "protest_goalMinority group",
      "commitment_to_nonviolenceYes"
    )
    treatment_labels <- c(
      sub("protester_identity", "", identity_terms),
      "Minority group goal",
      "Commitment to nonviolence"
    )

    bind_rows(lapply(
      names(study2_outcome_labels),
      function(outcome) {
        analyze_spec(
          data_country,
          reformulate(
            c(
              "protester_identity",
              "protest_goal",
              "commitment_to_nonviolence"
            ),
            outcome
          ),
          treatment_terms,
          paste(
            "Study 2",
            first(data_country$country),
            study2_outcome_labels[[outcome]],
            treatment_labels,
            sep = ": "
          ),
          "Manekin and Mitts (2022)",
          vcov_estimator = NULL,
          alpha = 0.05,
          counterfactual_alphas = counterfactual_alphas,
          eval_n = 50
        )
      }
    ))
  }
))

manekin_findings <- bind_rows(
  manekin_study1_findings,
  manekin_study2_findings
)

write_csv(
  manekin_findings,
  here("tables", "apsr", "manekin.csv")
)
