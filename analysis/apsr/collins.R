suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(871228)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

controls <- c(
  "trust_pre", "board_dialogue", "prior_attendance", "board_involvement",
  "not_active_in_schools", "school_satisfaction", "teacher_pay_issue",
  "school_funding_issue", "white", "low_income", "female"
)

# REVIEW TARGET: the four experimental coefficients in Figure 6 (posttreatment
# trust) and Figure 8 (willingness to attend): Participation and Deliberation
# versus Standard Meeting in each model. They are 0.048, 0.068, 0.045, and
# 0.049, respectively. The formulas below reproduce the displayed controls;
# the official code uses lm() SEs and the plots use 95% CIs.
collins_findings <- bind_rows(lapply(
  c("trust_post", "willingness_to_attend"),
  function(outcome) {
    outcome_label <- recode(
      outcome,
      trust_post = "Post-treatment trust",
      willingness_to_attend = "Willingness to attend"
    )

    analyze_spec(
      collins,
      reformulate(c("treatment", controls), response = outcome),
      c("treatmentParticipation", "treatmentDeliberation"),
      paste(
        outcome_label,
        c("participation versus standard", "deliberation versus standard"),
        sep = ": "
      ),
      "Collins (2021)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(
  collins_findings,
  here("tables", "apsr", "collins.csv")
)
