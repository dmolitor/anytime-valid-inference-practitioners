suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(770647)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figures 3, 5, and 6. Figures 3 and 5 report all randomized
# condition contrasts for Studies 1, 3a, and 3b. Figure 6 reports the full
# randomized ad-quality x scandal specification in Study 4. Each figure uses
# 95% confidence intervals, so alpha = 0.05 is two-sided.
early_studies <- ryan |>
  filter(study != "Study 4")

early_findings <- bind_rows(lapply(
  split(early_studies, interaction(early_studies$study, early_studies$outcome, drop = TRUE)),
  function(data_panel) {
    study <- first(data_panel$study)
    formula <- if (study == "Study 3a") {
      outcome_value ~ factor(condition) + factor(uncertainty)
    } else {
      outcome_value ~ factor(condition)
    }
    terms <- grep(
      "^factor\\(condition\\)",
      colnames(model.matrix(formula, data_panel)),
      value = TRUE
    )

    analyze_spec(
      data_panel,
      formula,
      terms,
      paste(study, gsub("_", " ", first(data_panel$outcome)), terms, sep = ": "),
      "Ryan and Krupnikov (2021)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

study4_findings <- bind_rows(lapply(
  split(filter(ryan, study == "Study 4"), filter(ryan, study == "Study 4")$outcome),
  function(data_panel) {
    outcome <- first(data_panel$outcome)
    formula <- if (outcome == "explicit") {
      outcome_value ~ factor(ad_condition) * scandal + factor(uncertainty)
    } else {
      outcome_value ~ factor(ad_condition) * scandal
    }
    terms <- grep(
      "^factor\\(ad_condition\\)|^scandal$",
      colnames(model.matrix(formula, data_panel)),
      value = TRUE
    )

    analyze_spec(
      data_panel,
      formula,
      terms,
      paste("Study 4", outcome, terms, sep = ": "),
      "Ryan and Krupnikov (2021)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

ryan_findings <- bind_rows(early_findings, study4_findings)

write_csv(
  ryan_findings,
  here("tables", "apsr", "ryan.csv")
)
