suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(666748)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table V's eight Nairobi regressions, specifically the
# Treatment x Opposition Supporter row in columns 1-8. In Health, Education,
# Water, Roads order, the coefficients are -17.62, 3.91, 6.56, 4.15 for
# Treatment 1 and -14.80, 3.74, 6.07, 3.41 for Treatment 2. Table V estimates
# each model only among respondents with the corresponding treatment-specific
# outcome (N = 387 for Treatment 1 and N = 600 for Treatment 2); it does not
# stack in the control-group outcome. The official Stata models use
# vce(robust), reproduced by HC1, and two-sided alpha = 0.05.
touchton_controls <- c(
  "opposition_supporter", "age", "gender", "cso_leader",
  "prior_participation"
)
touchton_specs <- tibble(
  outcome = c(
    "health_1", "education_1", "water_1", "roads_1",
    "health_2", "education_2", "water_2", "roads_2"
  ),
  treatment = c(rep("treatment_1", 4), rep("treatment_2", 4)),
  interaction = c(
    rep("treatment_1_opposition", 4),
    rep("treatment_2_opposition", 4)
  ),
  finding = c(
    "Treatment 1 x opposition: health", "Treatment 1 x opposition: education",
    "Treatment 1 x opposition: water", "Treatment 1 x opposition: roads",
    "Treatment 2 x opposition: health", "Treatment 2 x opposition: education",
    "Treatment 2 x opposition: water", "Treatment 2 x opposition: roads"
  )
)

touchton_findings <- bind_rows(lapply(
  seq_len(nrow(touchton_specs)),
  \(i) analyze_spec(
    touchton,
    reformulate(
      c(touchton_specs$treatment[[i]], touchton_specs$interaction[[i]], touchton_controls),
      touchton_specs$outcome[[i]]
    ),
    touchton_specs$interaction[[i]],
    touchton_specs$finding[[i]],
    "Touchton and Wampler (2023)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(
  touchton_findings,
  here("tables", "apsr", "touchton.csv")
)
