suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(263111)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: manuscript Table 4, Main Model. It estimates all four motive
# primes simultaneously against placebo. The authors explicitly report upper-
# tail one-sided p-values, so the anytime-valid analysis uses greater-than
# alpha = 0.05 as well.
thal_findings <- analyze_spec(
  thal,
  economic_conservatism ~ condition,
  c(
    "conditionConcrete", "conditionConspicuous consumption",
    "conditionSelf-esteem", "conditionSocial approval"
  ),
  c(
    "Concrete motive", "Conspicuous-consumption motive",
    "Self-esteem motive", "Social-approval motive"
  ),
  "Thal (2020)",
  vcov_estimator = NULL,
  alpha = 0.05,
  alternative = "greater",
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 50
)

write_csv(thal_findings, here("tables", "apsr", "thal.csv"))
