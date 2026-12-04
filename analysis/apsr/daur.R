suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(789355)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all nine OLS treatment effects printed over the braces in
# Figures 3 and 4. Point estimates plotted without braces are adjusted or
# unadjusted group means, not additional treatment-effect findings.
#
# EXACT PAPER CHECK:
# - Figure 3, Germany: Supplementary Table SI9, columns 1-3, row "CDU Leg".
#   Legitimacy = 0.09 (0.02), tolerance = 0.08 (0.02), and against boycott =
#   0.13 (0.02). These compare CDU legitimizing with CDU delegitimizing.
# - Figure 3, Sweden: Supplementary Table SI10, columns 1-3, row "M Leg".
#   Legitimacy = 0.03 (0.02), tolerance = -0.00 (0.02), and ministers =
#   0.08 (0.02). These compare M legitimizing with M delegitimizing and adjust
#   for party affiliation, as explained in main-text footnote 6.
# - Figure 4, Sweden: Supplementary Table SI11, columns 1-3, first row
#   "M Leg & C Deleg (ref: M Leg)". Legitimacy = 0.01 (0.02), tolerance =
#   0.02 (0.01), and ministers = 0.01 (0.02). These compare the combined
#   M-legitimizing/C-delegitimizing condition with M legitimizing alone and
#   also adjust for party affiliation.
#
# The paper reports ordinary OLS standard errors and two-sided p-values. Its
# figures distinguish p < 0.05 from p < 0.10, so the reanalysis uses the
# conventional two-sided alpha = 0.05 threshold.

daur_alpha <- 0.05
daur_eval_n <- 50
daur_outcomes <- c(
  perceived_legitimacy = "Legitimacy",
  tolerance = "Tolerance"
)
daur_germany_outcomes <- c(
  daur_outcomes,
  against_boycott = "Against boycott"
)
daur_sweden_outcomes <- c(
  daur_outcomes,
  minister_acceptance = "Ministers"
)

analyze_daur_figure <- function(data, outcomes, figure, country, adjust = FALSE) {
  bind_rows(lapply(names(outcomes), function(outcome) {
    analyze_spec(
      data,
      reformulate(
        c("treated", if (adjust) "party_affiliation"),
        response = outcome
      ),
      "treated",
      paste0("Figure ", figure, ", ", country, ": ", outcomes[[outcome]]),
      "Daur (2025)",
      order_cluster = "respondent_id",
      vcov_estimator = NULL,
      alpha = daur_alpha,
      alternative = "two.sided",
      counterfactual_alphas = counterfactual_alphas,
      eval_n = daur_eval_n
    )
  }))
}

germany_figure3 <- daur |>
  filter(
    country == "Germany",
    treatment %in% c("Delegitimation", "Legitimation")
  ) |>
  mutate(treated = as.integer(treatment == "Legitimation"))

sweden_figure3 <- daur |>
  filter(
    country == "Sweden",
    treatment %in% c("Delegitimation", "Legitimation")
  ) |>
  mutate(treated = as.integer(treatment == "Legitimation"))

sweden_figure4 <- daur |>
  filter(
    country == "Sweden",
    treatment %in% c(
      "Legitimation", "Legitimation + counter-delegitimation"
    )
  ) |>
  mutate(
    treated = as.integer(
      treatment == "Legitimation + counter-delegitimation"
    )
  )

daur_findings <- bind_rows(
  analyze_daur_figure(
    germany_figure3,
    daur_germany_outcomes,
    figure = 3,
    country = "Germany"
  ),
  analyze_daur_figure(
    sweden_figure3,
    daur_sweden_outcomes,
    figure = 3,
    country = "Sweden",
    adjust = TRUE
  ),
  analyze_daur_figure(
    sweden_figure4,
    daur_sweden_outcomes,
    figure = 4,
    country = "Sweden",
    adjust = TRUE
  )
)

write_csv(daur_findings, here("tables", "apsr", "daur.csv"))
