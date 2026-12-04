suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(76155)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Appendix Table F.4, covariate-adjusted columns. Replicate all
# six pre-registered treatment effects: male-leader and Maratha/dominant-caste
# leader cues on authority, pliability, and backlash. The adjusted authority
# estimates also correspond to Figure 6 in the main paper. The authors use HC2
# robust standard errors; reported 95% CIs imply two-sided alpha = 0.05.
heinze_alpha <- 0.05
heinze_eval_n <- 50
heinze_controls <- c(
  "rural",
  "age",
  "respondent_gender",
  "religion",
  "caste",
  "education",
  "prior_vote",
  "knowledge_local_politics",
  "gender_norms"
)
heinze_outcomes <- c(
  authority = "Authority",
  pliability = "Pliability",
  backlash = "Backlash"
)

heinze_findings <- bind_rows(lapply(
  names(heinze_outcomes),
  \(outcome) bind_rows(
    analyze_spec(
      heinze,
      reformulate(c("male_leader", heinze_controls), response = outcome),
      "male_leader",
      paste0("Table F.4: Male advantage in ", heinze_outcomes[[outcome]]),
      "Heinze et al. (2026)",
      vcov_estimator = "HC2",
      alpha = heinze_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = heinze_eval_n
    ),
    analyze_spec(
      heinze,
      reformulate(c("dominant_caste", heinze_controls), response = outcome),
      "dominant_caste",
      paste0(
        "Table F.4: Dominant caste advantage in ",
        heinze_outcomes[[outcome]]
      ),
      "Heinze et al. (2026)",
      vcov_estimator = "HC2",
      alpha = heinze_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = heinze_eval_n
    )
  )
))

write_csv(heinze_findings, here("tables", "apsr", "heinze.csv"))
