suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(354543)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: main-text Figure 2 (the coefficient plot produced as
# effects_test.pdf by the official code): all eight information/question
# coefficients for policy and admission support in the existing-policy and
# policy-outcomes experiments. In the figure's displayed order, the estimates
# round to 0.10, 0.08, 0.10, 0.13, 0.30, 0.13, 0.30, and -0.01. The official
# Stata regressions use conventional OLS SEs and two-sided alpha = 0.05.
refugee_controls <- c(
  "democrat", "republican", "political_interest", "education", "female",
  "foreign_born_parent", "white"
)
thorson_specs <- list(
  list(
    filter = c(3, 4, 5),
    terms = c("outcome_information", "outcome_questions"),
    label = "Outcome experiment"
  ),
  list(
    filter = c(1, 2, 5),
    terms = c("policy_information", "policy_questions"),
    label = "Existing-policy experiment"
  )
)

# Construct the four published regressions explicitly to keep their samples
# and treatment indicators transparent for review.
thorson_findings <- bind_rows(lapply(
  thorson_specs,
  \(spec) {
    data_spec <- filter(thorson, condition %in% spec$filter)
    bind_rows(lapply(
      names(c(policy_support = "Policy support", admission_support = "Admission support")),
      \(outcome) analyze_spec(
        data_spec,
        reformulate(c(spec$terms, refugee_controls), outcome),
        spec$terms,
        paste(
          c(policy_support = "Policy support", admission_support = "Admission support")[[outcome]],
          spec$label,
          spec$terms,
          sep = ": "
        ),
        "Thorson and Abdelaaty (2023)",
        vcov_estimator = NULL,
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 50
      )
    ))
  }
))

write_csv(
  thorson_findings,
  here("tables", "apsr", "thorson.csv")
)
