suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(575862)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 1, Rows 1-3 and Table 2, Rows 1-3; self vigilantism,
# neighbors' vigilantism, and punishment, separately for India and Pakistan.
# The authors' star cutoffs use two-sided alpha = 0.05 as the main threshold.
badrinathan_terms <- c("correction", "police_investigate", "police_prosecute")
badrinathan_outcomes <- c(
  self_vigilantism = "Self vigilantism",
  neighbor_vigilantism = "Neighbor vigilantism",
  punish_mob = "Punish mob"
)
badrinathan_eval_n <- 50
badrinathan_findings <- bind_rows(lapply(
  levels(badrinathan$country),
  \(country_name) bind_rows(lapply(
    names(badrinathan_outcomes),
    \(outcome) analyze_spec(
      filter(badrinathan, country == country_name),
      reformulate(c(badrinathan_terms, "vignette", "district"), outcome),
      badrinathan_terms,
      paste(
        country_name, badrinathan_outcomes[[outcome]], badrinathan_terms,
        sep = ": "
      ),
      "Badrinathan et al. (2025)",
      cluster = "respondent_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = badrinathan_eval_n
    )
  ))
))

write_csv(badrinathan_findings, here("tables", "apsr", "badrinathan.csv"))
