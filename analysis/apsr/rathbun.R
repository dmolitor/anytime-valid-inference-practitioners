suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(398415)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 15 estimates plotted in main-text Figure 2 (Survey 1,
# Qualtrics) and all 9 estimates plotted in main-text Figure 3 (Survey 2,
# Prolific). The underlying regression outputs appear in Supplementary Tables
# A4--A6 and A11--A13, respectively. In each panel, the race-unspecified model
# supplies the ATE; the coefficient on democracy in each interacted model is
# the ACDE fixing race; and the democracy-by-race-unspecified interaction is
# the portion of the democracy effect eliminated by fixing race.
#
# The figures report 95% and 90% confidence intervals. We use their principal
# conventional threshold: two-sided alpha = 0.05. The authors fit lm_robust()
# with its default HC2 covariance estimator, so the fixed and anytime-valid
# specifications below also use HC2.

rathbun_groups <- c("All respondents", "High ethnocentrism", "Low ethnocentrism")
rathbun_eval_n <- 25

rathbun_by_group <- function(data) {
  bind_rows(
    mutate(data, respondent_group = "All respondents"),
    filter(data, high_ethnocentrism == 1) |>
      mutate(respondent_group = "High ethnocentrism"),
    filter(data, high_ethnocentrism == 0) |>
      mutate(respondent_group = "Low ethnocentrism")
  ) |>
    mutate(respondent_group = factor(respondent_group, levels = rathbun_groups)) |>
    group_by(respondent_group) |>
    group_split(.keep = TRUE)
}

qualtrics_findings <- rathbun |>
  filter(survey == "Qualtrics") |>
  rathbun_by_group() |>
  lapply(\(data_group) {
    group_label <- as.character(first(data_group$respondent_group))

    bind_rows(
      analyze_spec(
        filter(data_group, target_race == "unspecified"),
        support_nuclear_strike ~ democracy,
        "democracy",
        paste("Survey 1:", group_label, "- democracy ATE"),
        "Rathbun et al. (2025)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = rathbun_eval_n
      ),
      analyze_spec(
        filter(data_group, target_race %in% c("unspecified", "white")) |>
          mutate(race_unspecified = as.numeric(target_race == "unspecified")),
        support_nuclear_strike ~ democracy * race_unspecified,
        c("democracy", "democracy:race_unspecified"),
        c(
          paste("Survey 1:", group_label, "- democracy ACDE fixing race as white"),
          paste("Survey 1:", group_label, "- democracy effect eliminated by fixing race as white")
        ),
        "Rathbun et al. (2025)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = rathbun_eval_n
      ),
      analyze_spec(
        filter(data_group, target_race %in% c("unspecified", "nonwhite")) |>
          mutate(race_unspecified = as.numeric(target_race == "unspecified")),
        support_nuclear_strike ~ democracy * race_unspecified,
        c("democracy", "democracy:race_unspecified"),
        c(
          paste("Survey 1:", group_label, "- democracy ACDE fixing race as nonwhite"),
          paste("Survey 1:", group_label, "- democracy effect eliminated by fixing race as nonwhite")
        ),
        "Rathbun et al. (2025)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = rathbun_eval_n
      )
    )
  }) |>
  bind_rows()

prolific_findings <- rathbun |>
  filter(survey == "Prolific") |>
  rathbun_by_group() |>
  lapply(\(data_group) {
    group_label <- as.character(first(data_group$respondent_group))

    bind_rows(
      analyze_spec(
        filter(data_group, target_race == "unspecified"),
        support_nuclear_strike ~ democracy,
        "democracy",
        paste("Survey 2:", group_label, "- democracy ATE"),
        "Rathbun et al. (2025)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = rathbun_eval_n
      ),
      analyze_spec(
        mutate(data_group, race_unspecified = as.numeric(target_race == "unspecified")),
        support_nuclear_strike ~ democracy * race_unspecified,
        c("democracy", "democracy:race_unspecified"),
        c(
          paste("Survey 2:", group_label, "- democracy ACDE fixing race as nonwhite"),
          paste("Survey 2:", group_label, "- democracy effect eliminated by fixing race as nonwhite")
        ),
        "Rathbun et al. (2025)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = rathbun_eval_n
      )
    )
  }) |>
  bind_rows()

rathbun_findings <- bind_rows(qualtrics_findings, prolific_findings)

write_csv(rathbun_findings, here("tables", "apsr", "rathbun.csv"))
