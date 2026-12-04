suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(691057)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the five coefficients in Table 1, columns 2 (Study 1) and 4
# (Study 2), which underlie Figure 1. Column 2 reports 0.118, 0.054, 0.189,
# -0.125, and -0.134; column 4 reports 0.047, -0.029, 0.066, -0.039, and
# -0.042, in the term order below. The authors use ordinary OLS standard
# errors and 95% inference.
zarate_terms <- c(
  "candidate_raceHispanic candidate",
  "languageNon-native Spanish",
  "languageSpanish",
  "candidate_raceHispanic candidate:languageNon-native Spanish",
  "candidate_raceHispanic candidate:languageSpanish"
)
zarate_term_labels <- c(
  "Hispanic candidate",
  "Non-native Spanish",
  "Spanish",
  "Hispanic candidate x non-native Spanish",
  "Hispanic candidate x Spanish"
)

zarate_findings <- bind_rows(lapply(
  c("Study 1", "Study 2"),
  \(study_name) analyze_spec(
    filter(zarate, study == study_name),
    candidate_evaluation ~ candidate_race * language,
    zarate_terms,
    paste(study_name, zarate_term_labels, sep = ": "),
    "Zárate et al. (2024)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))

write_csv(zarate_findings, here("tables", "apsr", "zarate.csv"))
