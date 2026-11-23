suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(35759)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 1, columns 1-2, and Table 2, column 1. This includes the
# overall minority-name effect, its heterogeneity by politicians' minority
# status, and all three randomized coefficients in the full majority-
# politician vote-cue specification. The official code uses conventional lm()
# SEs and marks two-sided p < 0.05.
table1_data <- dinesen |>
  filter(sample == "Table 1")

table2_data <- dinesen |>
  filter(sample == "Table 2", minority_politician == 0)

dinesen_findings <- bind_rows(
  analyze_spec(
    table1_data,
    response ~ minority_name,
    "minority_name",
    "Table 1 column 1: minority-name treatment",
    "Dinesen, Dahl, and Schioler (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    table1_data,
    response ~ minority_name * minority_politician,
    c("minority_name", "minority_name:minority_politician"),
    c(
      "Table 1: minority-name treatment",
      "Table 1: minority name x minority politician"
    ),
    "Dinesen, Dahl, and Schioler (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    table2_data,
    response ~ minority_name * vote_cue,
    c("minority_name", "vote_cue", "minority_name:vote_cue"),
    c(
      "Table 2: minority-name treatment",
      "Table 2: vote cue",
      "Table 2: minority name x vote cue"
    ),
    "Dinesen, Dahl, and Schioler (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

write_csv(
  dinesen_findings,
  here("tables", "apsr", "dinesen.csv")
)
