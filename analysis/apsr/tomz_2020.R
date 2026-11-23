suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(447131)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Appendix Figure A8, page 23. The figure reports the ITT effect
# of each intervention relative to the randomized Stay Out condition for three
# democratic-attitude outcomes. We retain the three headline intervention
# categories shown in bold: Endorsement, Threat, and Operation. The plotted
# 95% confidence intervals imply two-sided alpha = 0.05.
#
# The authors define Operation as the unweighted average of the four operation
# types. The three sum-to-zero nuisance contrasts below reproduce that estimand
# and its cluster-robust SE exactly; see fx_bymode.ado in the replication files.
outcome_labels <- c(
  distrust_results = "Distrust results",
  lose_faith = "Lose faith",
  avoid_voting = "Avoid voting"
)

tomz_2020_findings <- bind_rows(lapply(names(outcome_labels), function(outcome) {
  data_outcome <- tomz_2020 |>
    filter(.data$outcome == .env$outcome) |>
    droplevels()

  endorsement_threat <- analyze_spec(
    data_outcome,
    outcome_value ~ intervention,
    c("interventionEndorsement", "interventionThreat"),
    paste(
      "Appendix Figure A8",
      outcome_labels[[outcome]],
      c("Endorsement vs Stay out", "Threat vs Stay out"),
      sep = ": "
    ),
    "Tomz and Weeks (2020)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )

  data_operation <- data_outcome |>
    filter(intervention %in% c(
      "Stay out", "Give money", "Spread truth", "Spread lies", "Hack machines"
    )) |>
    mutate(
      operation = as.numeric(intervention != "Stay out"),
      operation_contrast_1 = case_when(
        intervention == "Give money" ~ 1,
        intervention == "Hack machines" ~ -1,
        TRUE ~ 0
      ),
      operation_contrast_2 = case_when(
        intervention == "Spread truth" ~ 1,
        intervention == "Hack machines" ~ -1,
        TRUE ~ 0
      ),
      operation_contrast_3 = case_when(
        intervention == "Spread lies" ~ 1,
        intervention == "Hack machines" ~ -1,
        TRUE ~ 0
      )
    )

  operation <- analyze_spec(
    data_operation,
    outcome_value ~ operation + operation_contrast_1 + operation_contrast_2 +
      operation_contrast_3,
    "operation",
    paste(
      "Appendix Figure A8",
      outcome_labels[[outcome]],
      "Operation vs Stay out",
      sep = ": "
    ),
    "Tomz and Weeks (2020)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )

  bind_rows(endorsement_threat, operation)
}))

write_csv(tomz_2020_findings, here("tables", "apsr", "tomz_2020.csv"))
