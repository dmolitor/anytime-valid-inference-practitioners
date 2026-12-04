suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(654160)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the complete set of primary treatment contrasts underlying all
# five main-text results figures (24 findings total).
#
# - Figure 1 (Experiment 1): eight Mixed-versus-Pro and Con-versus-Pro effects,
#   estimated separately by accuracy/directional prime and by attitude strength/
#   certainty. These are the exact subgroup regressions used to draw Figure 1
#   in the authors' Replication.Rmd. ASD Table A1 instead reports a single
#   interacted model, so it is related but does not numerically tabulate these
#   eight subgroup-model coefficients.
# - Figure 2 (Experiment 2): the analogous eight contrasts for respondents'
#   CORE issue. These are the exact subgroup regressions used to draw Figure 2.
#   ASD Table A2 reports the related full model combining core and peripheral
#   issues and therefore does not numerically tabulate these subgroup fits.
# - Figure 3 (Experiment 3): confirm the two adjusted treatment coefficients
#   against ASD Table A3, columns 2 and 4, Treatment row: -0.510 for attitude
#   strength and -0.005 for attitude certainty.
# - Figure 4 (Experiment 4): confirm against ASD Table A4, columns 1 and 3,
#   High Valence Counterargument row: 0.18 for extremity and 0.19 for defense.
# - Figure 5 (Experiment 5): confirm against ASD Table A5, columns 1 and 3,
#   Low/High Valence rows: 0.09/0.20 for extremity and -0.22/-0.06 for defense.
#
# Figures 1-2 describe respondent-clustered uncertainty, but each subgroup has
# exactly one row per respondent; their CR2 estimator therefore reduces to HC2.
# We use respondent_id as the arrival unit and HC2 throughout. Every figure
# reports 95% confidence intervals, so all tests use the paper's implied
# two-sided alpha = 0.05.

velez_alpha <- 0.05
velez_eval_n <- 50
early_outcomes <- c(
  attitude_strength = "Attitude strength",
  attitude_certainty = "Attitude certainty"
)

early_study_findings <- function(data, study_number, figure_number) {
  bind_rows(lapply(
    levels(data$motivation),
    function(motivation_group) {
      data_group <- filter(data, motivation == motivation_group)

      bind_rows(lapply(names(early_outcomes), function(outcome) {
        baseline <- if (outcome == "attitude_strength") {
          "pre_attitude_strength"
        } else {
          "pre_attitude_certainty"
        }

        analyze_spec(
          data_group,
          reformulate(c(baseline, "information"), response = outcome),
          c("informationMixed", "informationCon"),
          paste0(
            "Figure ", figure_number, ", Experiment ", study_number, ": ",
            motivation_group, " prime - ", early_outcomes[[outcome]],
            c(" (Mixed vs. Pro)", " (Con vs. Pro)")
          ),
          "Velez and Liu (2025)",
          order_cluster = "respondent_id",
          vcov_estimator = "HC2",
          alpha = velez_alpha,
          counterfactual_alphas = counterfactual_alphas,
          eval_n = velez_eval_n
        )
      }))
    }
  ))
}

study1_findings <- early_study_findings(velez$study1, 1, 1)
study2_findings <- early_study_findings(velez$study2, 2, 2)

study3_controls <- c(
  "age", "education", "household_income", "ideology", "white", "party"
)
study3_findings <- bind_rows(lapply(names(early_outcomes), function(outcome) {
  analyze_spec(
    velez$study3,
    reformulate(c("treatment", study3_controls), response = outcome),
    "treatment",
    paste("Figure 3, Experiment 3:", early_outcomes[[outcome]]),
    "Velez and Liu (2025)",
    vcov_estimator = "HC2",
    alpha = velez_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = velez_eval_n
  )
}))

late_outcomes <- c(
  attitude_extremity = "Attitude extremity",
  attitude_defense = "Attitude defense"
)
late_study_controls <- c(
  "pre_attitude_strength", "pre_attitude_certainty", "age", "education",
  "household_income", "ideology", "political_participation",
  "political_knowledge", "party"
)

study4_findings <- bind_rows(lapply(names(late_outcomes), function(outcome) {
  analyze_spec(
    velez$study4,
    reformulate(c("treatment", late_study_controls), response = outcome),
    "treatment",
    paste("Figure 4, Experiment 4: High-valence argument on", late_outcomes[[outcome]]),
    "Velez and Liu (2025)",
    vcov_estimator = "HC2",
    alpha = velez_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = velez_eval_n
  )
}))

study5_data <- velez$study5 |>
  mutate(treatment = factor(treatment, levels = c(0, 1, 2)))
study5_findings <- bind_rows(lapply(names(late_outcomes), function(outcome) {
  analyze_spec(
    study5_data,
    reformulate(c("treatment", late_study_controls), response = outcome),
    c("treatment1", "treatment2"),
    paste(
      "Figure 5, Experiment 5:",
      c("Low-valence", "High-valence"), "argument on", late_outcomes[[outcome]]
    ),
    "Velez and Liu (2025)",
    vcov_estimator = "HC2",
    alpha = velez_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = velez_eval_n
  )
}))

velez_findings <- bind_rows(
  study1_findings,
  study2_findings,
  study3_findings,
  study4_findings,
  study5_findings
)

write_csv(velez_findings, here("tables", "apsr", "velez.csv"))
