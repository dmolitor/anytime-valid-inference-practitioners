suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(969597)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figure 4, which the figure note says is created from Table 2,
# column 2. The three treatment estimates are 0.23 (Women), 0.06 (Regime), and
# 0.08 (Trade-off), each versus control. Column 2 adds demographics but not the
# attitudinal controls in column 3. Figure 4 shows both 90% and 95% intervals,
# and Table 2 explicitly marks p < 0.10, so alpha = 0.10.
noh_terms <- c("treatmentWomen", "treatmentRegime", "treatmentTrade-Off")

noh_findings <- analyze_spec(
  noh,
  quota_support ~ female + age + education + income + married + unemployed +
    student + urban + amazigh + heard_of_quota + knows_quota_timing + treatment,
  noh_terms,
  c("Women prime", "Regime prime", "Trade-off prime"),
  "Noh, Grewal, and Kilavuz (2024)",
  vcov_estimator = NULL,
  alpha = 0.10,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 50
)

write_csv(noh_findings, here("tables", "apsr", "noh.csv"))
