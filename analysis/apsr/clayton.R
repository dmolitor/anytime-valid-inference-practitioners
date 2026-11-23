suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(510546)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the four pairwise treatment effects below are rows T1-T4 of
# Supplementary Information Table SI.6 and underlie Figure 2. The published
# comparisons are coded as all-male minus gender-balanced, so all four estimates
# are negative. Confirm the estimates and 95% CIs against Table SI.6.
# The paper reports conventional two-sided 5% tests, so alpha = 0.05.
clayton_alpha <- 0.05
clayton_eval_n <- 50

clayton_primary <- clayton |>
  filter(issue == "Sexual harassment")

clayton_gender_balanced <- clayton_primary |>
  filter(treatment %in% c("All-male", "Gender-balanced")) |>
  mutate(all_male = as.integer(treatment == "All-male"))

clayton_quota_elected <- clayton_primary |>
  filter(treatment %in% c("All-male", "Quota-elected gender-balanced")) |>
  mutate(all_male = as.integer(treatment == "All-male"))

clayton_findings <- bind_rows(
  analyze_spec(
    clayton_gender_balanced,
    substantive_legitimacy ~ all_male,
    "all_male",
    "Substantive legitimacy: all-male vs. gender-balanced",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = clayton_eval_n
  ),
  analyze_spec(
    clayton_quota_elected,
    substantive_legitimacy ~ all_male,
    "all_male",
    "Substantive legitimacy: all-male vs. quota gender-balanced",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = clayton_eval_n
  ),
  analyze_spec(
    clayton_gender_balanced,
    procedural_legitimacy ~ all_male,
    "all_male",
    "Procedural legitimacy: all-male vs. gender-balanced",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = clayton_eval_n
  ),
  analyze_spec(
    clayton_quota_elected,
    procedural_legitimacy ~ all_male,
    "all_male",
    "Procedural legitimacy: all-male vs. quota gender-balanced",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = clayton_eval_n
  )
)

write_csv(clayton_findings, here("tables", "apsr", "clayton.csv"))
