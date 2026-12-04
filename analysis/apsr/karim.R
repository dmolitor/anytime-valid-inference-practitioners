suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(955719)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
karim_eval_n <- 4

karim_controls <- c(
  "traditional_leadership", "land", "christian", "household_size"
)
karim_outcomes <- c(
  police_security = "Prefer police",
  police_abusive = "Police abusive",
  police_effective = "Police effective"
)

karim_outcome_data <- function(outcome) {
  filter(karim, .data$outcome == .env$outcome) |>
    mutate(any_police = as.numeric(treatment != "Control"))
}

# REVIEW TARGET: manuscript Table 2 in full. The output contains every
# treatment coefficient reported across its nine columns:
# - Columns 1--3: pooled male- or female-police assignment vs. control;
# - Columns 4--6: male-police vs. control and female-police vs. control;
# - Columns 7--9: female-police vs. male-police.
# The outcomes, in order within each block, are Prefer Police, Abusive, and
# Effective. Compare the 12 estimates and standard errors directly to the
# corresponding treatment rows in Table 2. All models include the published
# controls and neighborhood-clustered standard errors. The paper reports
# two-sided tests and uses p < 0.05 as its conventional threshold. Looks occur
# every four neighborhood clusters because the experiment has only 75 clusters
# in the control-comparison sample and 60 in the female-versus-male sample.

# Table 2, columns 1--3: one pooled police-treatment coefficient per outcome.
karim_pooled_findings <- lapply(
  seq_along(karim_outcomes),
  \(i) {
    outcome <- names(karim_outcomes)[[i]]
    analyze_spec(
      karim_outcome_data(outcome),
      reformulate(c("any_police", karim_controls), response = "outcome_value"),
      "any_police",
      paste0(
        "Table 2, column ", i, ": ", karim_outcomes[[i]],
        " - pooled police vs. control"
      ),
      "Karim (2020)",
      cluster = "neighborhood_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = karim_eval_n
    )
  }
) |>
  bind_rows()

# Table 2, columns 4--6: two treatment-arm coefficients per outcome.
karim_arm_findings <- lapply(
  seq_along(karim_outcomes),
  \(i) {
    outcome <- names(karim_outcomes)[[i]]
    analyze_spec(
      karim_outcome_data(outcome),
      reformulate(c("treatment", karim_controls), response = "outcome_value"),
      c("treatmentMale police", "treatmentFemale police"),
      c(
        paste0(
          "Table 2, column ", i + 3, ": ", karim_outcomes[[i]],
          " - male police vs. control"
        ),
        paste0(
          "Table 2, column ", i + 3, ": ", karim_outcomes[[i]],
          " - female police vs. control"
        )
      ),
      "Karim (2020)",
      cluster = "neighborhood_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = karim_eval_n
    )
  }
) |>
  bind_rows()

# Table 2, columns 7--9: one female-versus-male coefficient per outcome.
karim_gender_findings <- lapply(
  seq_along(karim_outcomes),
  \(i) {
    outcome <- names(karim_outcomes)[[i]]
    data_outcome <- karim_outcome_data(outcome) |>
      filter(treatment != "Control") |>
      droplevels()

    analyze_spec(
      data_outcome,
      reformulate(c("treatment", karim_controls), response = "outcome_value"),
      "treatmentFemale police",
      paste0(
        "Table 2, column ", i + 6, ": ", karim_outcomes[[i]],
        " - female police vs. male police"
      ),
      "Karim (2020)",
      cluster = "neighborhood_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = karim_eval_n
    )
  }
) |>
  bind_rows()

karim_finding_order <- c(
  paste0(
    "Table 2, column ", 1:3, ": ", karim_outcomes,
    " - pooled police vs. control"
  ),
  unlist(lapply(
    seq_along(karim_outcomes),
    \(i) c(
      paste0(
        "Table 2, column ", i + 3, ": ", karim_outcomes[[i]],
        " - male police vs. control"
      ),
      paste0(
        "Table 2, column ", i + 3, ": ", karim_outcomes[[i]],
        " - female police vs. control"
      )
    )
  )),
  paste0(
    "Table 2, column ", 7:9, ": ", karim_outcomes,
    " - female police vs. male police"
  )
)

karim_findings <- bind_rows(
  karim_pooled_findings,
  karim_arm_findings,
  karim_gender_findings
) |>
  arrange(match(finding, karim_finding_order))

write_csv(karim_findings, here("tables", "apsr", "karim.csv"))
