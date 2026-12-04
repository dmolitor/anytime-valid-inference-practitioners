suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(701745)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 12 unadjusted candidate-profile contrasts underlying main-
# text Figure 1. Inspect Appendix Table A1's unadjusted columns 1 and 3 for
# Democrats and 5 and 7 for Republicans, rows 2.profile2 through 4.profile2.
# For Republicans, likeability = .107/.147/.180 and competence =
# -.104/-.184/-.336; for Democrats, likeability = .368/.362/.352 and competence
# = .064/.067/-.189. The authors use ordinary Stata regressions with year
# indicators; Figure 1 displays 95% CIs, so alpha = 0.05 and IID inference.
karpowitz_terms <- c("profile2", "profile3", "profile4")
karpowitz_outcomes <- c("likeability_difference", "competence_difference")

karpowitz_findings <- bind_rows(lapply(
  c("Republican", "Democratic"),
  \(party_i) bind_rows(lapply(
    karpowitz_outcomes,
    \(outcome_i) analyze_spec(
      filter(karpowitz, primary == party_i),
      reformulate(c("profile", "year"), outcome_i),
      karpowitz_terms,
      paste(party_i, outcome_i, c("profile 2", "profile 3", "profile 4"), sep = ": "),
      "Karpowitz et al. (2024)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  ))
))

write_csv(karpowitz_findings, here("tables", "apsr", "karpowitz.csv"))
