suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(183881)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: every nonreference profile coefficient in Figures 1 and 2,
# numerically reported in Appendix Table A2, columns 1 and 2. Column 1 is
# -0.011, -0.016, -0.052, 0.428, 0.234, 0.101, 0.191; column 2 is -0.173,
# -0.069, -0.040, 0.237, 0.166, 0.014, 0.297, in the term order below. The
# figures use respondent-clustered 95% confidence intervals.
bush_terms <- c(
  "income2", "region2", "region3", "opposition2",
  "women_economic_rights2", "gender_quota2", "corruption2"
)
bush_labels <- c(
  "Lower-middle income", "Asia", "Middle East", "Easier opposition",
  "More equal women's economic rights", "30% gender quota", "Low corruption"
)
bush_outcomes <- c("democratic", "selected_for_aid")
bush_outcome_labels <- c("Viewed as democratic", "Selected for aid")

bush_findings <- bind_rows(lapply(
  seq_along(bush_outcomes),
  \(i) analyze_spec(
    bush,
    reformulate(
      c("income", "region", "opposition", "women_economic_rights", "gender_quota", "corruption"),
      bush_outcomes[[i]]
    ),
    bush_terms,
    paste(bush_outcome_labels[[i]], bush_labels, sep = ": "),
    "Bush, Donno, and Zetterberg (2024)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(bush_findings, here("tables", "apsr", "bush.csv"))
