suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(394394)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Tables 3--5. Table 3 reports the pooled and separate media-
# literacy training effects. Tables 4--5 report the prespecified interactions
# with BJP support for all false stories and for pro- and anti-BJP stories.
# The tables use conventional two-sided significance stars at alpha = 0.05.
badrinathan_2021_findings <- bind_rows(
  analyze_spec(
    badrinathan_2021,
    misinformation_accuracy ~ treatment,
    "treatment",
    "Table 3: either media-literacy training",
    "Badrinathan (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    badrinathan_2021,
    misinformation_accuracy ~ treatment_arm,
    c("treatment_armTraining 1", "treatment_armTraining 2"),
    c("Table 3: training 1", "Table 3: training 2"),
    "Badrinathan (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    badrinathan_2021,
    misinformation_accuracy ~ treatment * bjp_supporter,
    c("treatment", "treatment:bjp_supporter"),
    c("Table 4: training effect", "Table 4: training x BJP supporter"),
    "Badrinathan (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    badrinathan_2021,
    pro_bjp_false_accuracy ~ treatment * bjp_supporter,
    c("treatment", "treatment:bjp_supporter"),
    c("Table 5: pro-BJP stories: training", "Table 5: pro-BJP stories: training x BJP supporter"),
    "Badrinathan (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    badrinathan_2021,
    anti_bjp_false_accuracy ~ treatment * bjp_supporter,
    c("treatment", "treatment:bjp_supporter"),
    c("Table 5: anti-BJP stories: training", "Table 5: anti-BJP stories: training x BJP supporter"),
    "Badrinathan (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

write_csv(
  badrinathan_2021_findings,
  here("tables", "apsr", "badrinathan_2021.csv")
)
