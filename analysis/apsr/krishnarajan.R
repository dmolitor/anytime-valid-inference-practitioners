suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(893171)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the six focal coefficients from the respondent-clustered OLS
# model underlying main-text Figure 1 (Appendix J1, first results column). In
# term order below, they are -1.059, -.786, -1.319, .159, .050, and .142. These
# are the three nonbaseline profile indicators and their ideology interactions
# from `reg dem i.treat##c.left_right, cluster(respondent_id)` in the author
# code. Figure 1 uses 95% intervals, so alpha = 0.05. Respondents, not their five
# profile ratings, arrive sequentially.
rationalizing_terms <- c(
  "regular_right", "undemocratic_left", "undemocratic_right",
  "regular_right:left_right", "undemocratic_left:left_right",
  "undemocratic_right:left_right"
)

krishnarajan_findings <- analyze_spec(
  krishnarajan,
  reformulate(
    c(
      "regular_right", "undemocratic_left", "undemocratic_right",
      "left_right", "regular_right:left_right",
      "undemocratic_left:left_right", "undemocratic_right:left_right"
    ),
    "democratic_perception"
  ),
  rationalizing_terms,
  c(
    "Regular right profile", "Undemocratic left profile",
    "Undemocratic right profile", "Regular right x ideology",
    "Undemocratic left x ideology", "Undemocratic right x ideology"
  ),
  "Krishnarajan (2023)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 25
)

write_csv(
  krishnarajan_findings,
  here("tables", "apsr", "krishnarajan.csv")
)
