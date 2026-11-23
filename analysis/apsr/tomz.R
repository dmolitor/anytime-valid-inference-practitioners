suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(313389)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 1, Table 3. The democracy coefficient compares democratic
# with nondemocratic adversaries; the race coefficient compares white with
# nonwhite adversaries in the race-specified conditions.
# The table reports two-sided tests at alpha = 0.05.
tomz_alpha <- 0.05
tomz_eval_n <- 50
tomz_race_sample <- tomz |>
  filter(target_race %in% c("nonwhite", "white")) |>
  mutate(target_race = relevel(droplevels(target_race), ref = "nonwhite"))

tomz_findings <- analyze_spec(
  tomz_race_sample,
  strike ~ democracy + target_race + age + gender + race + education + party,
  c("democracydem", "target_racewhite"),
  c("Democratic adversary", "White versus nonwhite adversary"),
  "Tomz et al. (2026)",
  alpha = tomz_alpha,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = tomz_eval_n
)

write_csv(tomz_findings, here("tables", "apsr", "tomz.csv"))
