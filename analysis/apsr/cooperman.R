suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(430726)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all five AMCEs in Figure 5 and Appendix Table A4: 0.268
# (strong participation), 0.169 (strong responsiveness), 0.076 (political
# endorsement), 0.018 (high competition), and 0.009 (constant leadership).
# The figure uses respondent-clustered 95% confidence intervals.
cooperman_terms <- c(
  "participationStrong Participation",
  "responsivenessStrong Responsiveness",
  "endorsementPolitical Endorsement",
  "competitionHigh Competition",
  "constant_leadershipConstant Leadership"
)
cooperman_labels <- c(
  "Strong participation", "Strong responsiveness", "Political endorsement",
  "High competition", "Constant leadership"
)

cooperman_findings <- analyze_spec(
  cooperman,
  bloc_voting ~ participation + responsiveness + endorsement + competition +
    constant_leadership,
  cooperman_terms,
  cooperman_labels,
  "Cooperman (2024)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 20
)

write_csv(cooperman_findings, here("tables", "apsr", "cooperman.csv"))
