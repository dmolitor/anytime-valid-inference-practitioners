suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(476971)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all preregistered interaction tests underlying main-text
# Figure 5 (Big Five experiment: General, Symbolic, Party Identity, Ideology,
# Trump Approval, Cultural, and Economic) and Figure 6 (Authoritarianism
# experiment: Ideology, Party Identity, and Symbolic). The plotted points are
# condition-specific slopes, but the p-values printed between conditions test
# the political-preference x politics-condition interactions replicated here.
# Figure 5 uses only respondents passing both attention checks and clusters SEs
# by respondent; Figure 6 uses conventional OLS SEs. The directional hypothesis
# is a positive interaction, so the paper reports one-sided p-values at alpha =
# 0.05 (equivalently, the figures display 90% two-sided confidence intervals).
figure5_order <- c("general", "symbolic", "pid", "ideology", "approval", "cultural", "economic")
figure6_order <- c("ideology", "pid", "symbolic")

figure5_data <- bakker |>
  filter(study == "Big Five")

figure6_data <- bakker |>
  filter(study == "Authoritarianism")

figure5_findings <- bind_rows(lapply(figure5_order, function(attitude) {
  data_attitude <- filter(figure5_data, attitude_dimension == attitude) |>
    droplevels()

  analyze_spec(
    data_attitude,
    closed_personality ~ political_preference * politics_condition +
      personality_dimension + gender + age + race + education,
    "political_preference:politics_condition",
    paste("Figure 5", gsub("_", " ", attitude), "interaction", sep = ": "),
    "Bakker, Lelkes, and Malka (2021)",
    cluster = "respondent_id",
    alpha = 0.05,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
}))

figure6_findings <- bind_rows(lapply(figure6_order, function(attitude) {
  data_attitude <- filter(figure6_data, attitude_dimension == attitude) |>
    droplevels()

  analyze_spec(
    data_attitude,
    closed_personality ~ political_preference * politics_condition +
      gender + age + race + education + participated_twice,
    "political_preference:politics_condition",
    paste("Figure 6", gsub("_", " ", attitude), "interaction", sep = ": "),
    "Bakker, Lelkes, and Malka (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
}))

bakker_findings <- bind_rows(figure5_findings, figure6_findings)

write_csv(
  bakker_findings,
  here("tables", "apsr", "bakker.csv")
)
