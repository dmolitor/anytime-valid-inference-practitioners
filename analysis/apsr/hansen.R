suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(796364)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the paper's only experimental sample (Sample 3), displayed in
# main-text Figure 2 and Tables 5 and 6. Read the Effort and Prosocial rows in
# all six columns. Table 5's pairs are .071/.141, .042/.105, and .047/.074;
# Table 6's are .282/.098, .277/.069, and .280/.070. Samples 1, 2, and 4 are
# observational and are deliberately excluded. The author code uses ordinary
# OLS and Figure 2 reports 95% intervals, so alpha = 0.05 and IID inference.
hansen_outcomes <- c(
  oppose_taxing_rich = "Oppose taxing the rich",
  demand_from_rich = "Demand from the rich",
  rich_inequality = "Rich inequality",
  support_welfare = "Support welfare",
  help_poor = "Help the poor",
  poor_inequality = "Poor inequality"
)

hansen_findings <- bind_rows(lapply(
  names(hansen_outcomes),
  \(outcome) analyze_spec(
    hansen,
    reformulate(c("effort", "prosocial"), outcome),
    c("effort", "prosocial"),
    paste(hansen_outcomes[[outcome]], c("Effort", "Prosocial"), sep = ": "),
    "Hansen (2023)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
))

write_csv(hansen_findings, here("tables", "apsr", "hansen.csv"))
