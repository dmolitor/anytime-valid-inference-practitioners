suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(184320)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: every nonreference AMCE displayed in both panels of main-text
# Figure 1, reported numerically in Supplementary Table A6, columns 1 and 5.
# In the term order below, personal-preference estimates are -.020, -.037,
# -.041, -.047, .042, -.046, .028, .004, .029, and -.026; institutional-
# preference estimates are -.041, -.017, -.028, -.018, -.003, -.028, -.006,
# -.006, .002, and -.006. Figure 1 uses 95% intervals.
boittin_terms <- c(
  "caste1", "caste2", "income2", "income3", "education2", "gender1",
  "age2", "age3", "age4", "age5"
)
boittin_labels <- c(
  "Brahmin vs Dalit", "Newar vs Dalit",
  "Middle income vs poor", "Wealthy vs poor",
  "Literate vs illiterate", "Male vs female",
  "Age 16 vs 14", "Age 18 vs 14", "Age 25 vs 14", "Age 45 vs 14"
)
boittin_outcomes <- c("personal_preference", "institutional_preference")
boittin_outcome_labels <- c("Personal preference", "Institutional preference")

boittin_findings <- bind_rows(lapply(
  seq_along(boittin_outcomes),
  \(i) analyze_spec(
    boittin,
    reformulate(
      c("caste", "income", "education", "gender", "age", "crime"),
      boittin_outcomes[[i]]
    ),
    boittin_terms,
    paste(boittin_outcome_labels[[i]], boittin_labels, sep = ": "),
    "Boittin, Fisher, and Mo (2024)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(boittin_findings, here("tables", "apsr", "boittin.csv"))
