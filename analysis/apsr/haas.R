suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(219876)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all six unadjusted treatment effects in main-text Figure 4 and
# Appendix Table B2: overall Exclusive/Inclusive = 0.0436/0.0743; Hindu =
# 0.0259/-0.0110; Muslim = 0.0623/0.1635. These are the authors' ordinary lm()
# models. Figure 4 displays 95% CIs, so the matching test uses alpha = 0.05.
haas_samples <- c("Overall", "Hindu", "Muslim")
haas_terms <- c("treatmentExclusive", "treatmentInclusive")

haas_findings <- bind_rows(lapply(
  haas_samples,
  \(sample_name) {
    data_i <- if (sample_name == "Overall") {
      haas
    } else {
      filter(haas, religion == sample_name)
    }
    analyze_spec(
      data_i,
      willingness_to_lead ~ treatment,
      haas_terms,
      paste(sample_name, c("Exclusive history", "Inclusive history"), sep = ": "),
      "Haas and Lindstam (2024)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  }
))

write_csv(haas_findings, here("tables", "apsr", "haas.csv"))
