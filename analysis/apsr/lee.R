suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(90238)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 18 treatment coefficients underlying main-text Figure 2,
# reported in Appendix Table A.1.1. For each of its six outcome columns, inspect
# the rows "Beneficiary: Alaskan Residents," "Beneficiary: Occidental Oil," and
# "Economic Benefit." The reference categories are all Americans and security
# benefits. The table reports HC1 robust SEs and flags p < 0.10 with one star,
# so the anytime-valid analysis uses the same alpha = 0.10 threshold.
lee_outcomes <- c(
  "benefit_to_us", "national_interest", "military_support",
  "national_pride", "personal_care", "tax_willingness"
)
lee_outcome_labels <- c(
  "Benefits the United States", "National interest", "Military support",
  "National pride", "Personal care", "Tax willingness"
)
lee_terms <- c(
  "beneficiaryAlaskans",
  "beneficiaryOil company employees",
  "benefit_typeEconomic"
)
lee_treatment_labels <- c(
  "Alaskans vs Americans",
  "Oil employees vs Americans",
  "Economic vs security benefit"
)

lee_findings <- bind_rows(lapply(
  seq_along(lee_outcomes),
  \(i) analyze_spec(
    lee,
    reformulate(c("beneficiary", "benefit_type"), lee_outcomes[[i]]),
    lee_terms,
    paste(lee_outcome_labels[[i]], lee_treatment_labels, sep = ": "),
    "Lee (2024)",
    vcov_estimator = "HC1",
    alpha = 0.10,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(lee_findings, here("tables", "apsr", "lee.csv"))
