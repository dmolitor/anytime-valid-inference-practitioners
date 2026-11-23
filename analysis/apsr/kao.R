suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(474721)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the pooled markers in Figures 2, 3, and 4. Read the
# gender-balanced and pro-women-decision estimates, respectively, as Figure 2:
# 0.080 and 0.659; Figure 3: 0.139 and 0.562; Figure 4: 0.016 and 0.418. These
# are covariate-adjusted pooled models with country fixed effects and HC0 SEs.
# The figures report 95% confidence intervals, so alpha = 0.05.
kao_outcomes <- c("right_decision", "committee_attitude", "public_acceptance")
kao_labels <- c("Right decision", "Committee attitude", "Public acceptance")
kao_terms <- c("gender_balanced", "pro_women_decision")

kao_findings <- bind_rows(lapply(
  seq_along(kao_outcomes),
  \(i) analyze_spec(
    kao,
    reformulate(
      c(kao_terms, "age", "education", "male", "country"),
      kao_outcomes[[i]]
    ),
    kao_terms,
    paste(kao_labels[[i]], c("gender-balanced committee", "pro-women decision"), sep = ": "),
    "Kao et al. (2024)",
    vcov_estimator = "HC0",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))

write_csv(kao_findings, here("tables", "apsr", "kao.csv"))
