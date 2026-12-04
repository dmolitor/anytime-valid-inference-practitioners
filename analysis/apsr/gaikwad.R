suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(738556)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

controls <- c(
  "female", "age", "muslim", "scheduled_caste_tribe", "primary_education",
  "income", "married", "residence_length", "owns_home"
)

# REVIEW TARGET: main-text Table 2 (all three T1 treatment cells) and main-text
# Table 5 (all six T2 treatment cells). The replication code reports upper-tail p-values for the
# prespecified positive effects, so both anytime-valid analyses use one-sided
# alpha = 0.05. T2 preserves the published weights, block fixed effects, and
# polling-station cluster-robust standard errors. Looks occur every four T2
# clusters because the treatment was blocked into small groups of clusters.
registration_data <- gaikwad |>
  filter(study == "Registration assistance")

outreach_data <- gaikwad |>
  filter(study == "Political outreach")

gaikwad_findings <- bind_rows(
  bind_rows(lapply(split(registration_data, registration_data$outcome), function(data_outcome) {
    outcome <- first(data_outcome$outcome)
    analyze_spec(
      data_outcome,
      reformulate(c("baseline_outcome", "treatment", controls), response = "outcome_value"),
      "treatment",
      paste("Registration assistance", gsub("_", " ", outcome), sep = ": "),
      "Gaikwad and Nellis (2021)",
      alpha = 0.05,
      alternative = "greater",
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  })),
  bind_rows(lapply(split(outreach_data, outreach_data$outcome), function(data_outcome) {
    outcome <- first(data_outcome$outcome)
    analyze_spec(
      data_outcome,
      reformulate(
        c("baseline_outcome", "treatment", controls, "factor(block)"),
        response = "outcome_value"
      ),
      "treatment",
      paste("Political outreach", gsub("_", " ", outcome), sep = ": "),
      "Gaikwad and Nellis (2021)",
      cluster = "cluster_id",
      weights = "weight",
      alpha = 0.05,
      alternative = "greater",
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 4
    )
  }))
)

write_csv(
  gaikwad_findings,
  here("tables", "apsr", "gaikwad.csv")
)
