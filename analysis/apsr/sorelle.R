suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(898666)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Main-text Table 1. The first four rows reproduce the narrow-
# and expansive-disclosure effects on contacting the CFPB and credit card
# company. The last row reproduces the expansive-visualization effect on the
# market-minus-government blame gap. The paper reports one-tailed tests and
# orients every difference in the hypothesized direction: increases in CFPB
# contact and reductions in credit-card-company contact and the blame gap.
sorelle_alpha <- 0.05
sorelle_eval_n <- 50

sorelle_findings <- bind_rows(
  analyze_spec(
    sorelle,
    contact_cfpb ~ narrow_treatment,
    "narrow_treatment",
    "Table 1: Narrow disclosure on CFPB contact",
    "SoRelle (2023)",
    vcov_estimator = NULL,
    alpha = sorelle_alpha,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = sorelle_eval_n
  ),
  analyze_spec(
    sorelle,
    contact_cfpb ~ expansive_treatment,
    "expansive_treatment",
    "Table 1: Expansive disclosure on CFPB contact",
    "SoRelle (2023)",
    vcov_estimator = NULL,
    alpha = sorelle_alpha,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = sorelle_eval_n
  ),
  analyze_spec(
    sorelle,
    I(-contact_lender) ~ narrow_treatment,
    "narrow_treatment",
    "Table 1: Narrow disclosure reduction in lender contact",
    "SoRelle (2023)",
    vcov_estimator = NULL,
    alpha = sorelle_alpha,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = sorelle_eval_n
  ),
  analyze_spec(
    sorelle,
    I(-contact_lender) ~ expansive_treatment,
    "expansive_treatment",
    "Table 1: Expansive disclosure reduction in lender contact",
    "SoRelle (2023)",
    vcov_estimator = NULL,
    alpha = sorelle_alpha,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = sorelle_eval_n
  ),
  analyze_spec(
    sorelle2,
    I(-blame_gap) ~ expansive_visualization,
    "expansive_visualization",
    "Table 1: Expansive visualization reduction in blame gap",
    "SoRelle (2023)",
    vcov_estimator = NULL,
    alpha = sorelle_alpha,
    alternative = "greater",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = sorelle_eval_n
  )
)

write_csv(sorelle_findings, here("tables", "apsr", "sorelle.csv"))
