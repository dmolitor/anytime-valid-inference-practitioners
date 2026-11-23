suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(974324)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all ten AMCEs in both panels of main-text Figure 2, reported
# numerically in Appendix Table 1's no-controls columns 1 (six-point outcome)
# and 3 (binary outcome). In term order below, the paper reports column 1 as
# .40, .83, .03, .24, .78 and column 3 as .11, .24, .02, .07, .25. Each AMCE
# is oriented as the stand-firm category relative to the back-down category,
# exactly as labeled in Appendix Table 1. Standard errors are clustered by
# respondent, and the figure uses two-sided alpha=.05.
goldfien_terms <- c(
  "coup", "repressed_protest", "proceeded_speech", "refused_compromise",
  "fought_crisis"
)

goldfien_term_labels <- c(
  "Coup (vs. nonviolent ascent)",
  "Repression (vs. allowed protests)",
  "Gave speech (vs. cancelled)",
  "Inflexible domestically (vs. compromised)",
  "Fought in past crisis (vs. backed down)"
)

goldfien_outcomes <- c(
  resolve = "Six-point resolve",
  resolve_binary = "Binary resolve"
)

goldfien_findings <- bind_rows(lapply(
  names(goldfien_outcomes),
  \(outcome) {
    analyze_spec(
      goldfien,
      reformulate(goldfien_terms, outcome),
      goldfien_terms,
      paste(goldfien_outcomes[[outcome]], goldfien_term_labels, sep = ": "),
      "Goldfien, Joseph, and McManus (2023)",
      cluster = "respondent_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  }
))

write_csv(
  goldfien_findings,
  here("tables", "apsr", "goldfien.csv")
)
