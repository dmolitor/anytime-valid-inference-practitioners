suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(487024)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: main-text Table 3, Model 3 (Realized saturation), the paper's
# stated primary specification for whether delegates spoke. Read the four
# treatment rows: Citizen-electoral .152 (.082), Citizen-upward .051 (.085),
# Firm-electoral .006 (.085), and Firm-upward .071 (.086). The author code uses
# ordinary OLS; Table 3 additionally reports RI p-values in square brackets.
# The paper explicitly evaluates findings at two-sided alpha = 0.05.
vietnam_terms <- c(
  "citizen_electoral", "citizen_upward", "firm_electoral", "firm_upward"
)

malesky_findings <- analyze_spec(
  malesky,
  reformulate(
    c(
      vietnam_terms, "full_time", "central_nominee", "competitive",
      "saturation_1", "saturation_2", "saturation_3", "saturation_4"
    ),
    "spoke"
  ),
  vietnam_terms,
  c(
    "Citizen electoral message", "Citizen upward message",
    "Firm electoral message", "Firm upward message"
  ),
  "Malesky, Todd, and Tran (2023)",
  vcov_estimator = NULL,
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 10
)

write_csv(
  malesky_findings,
  here("tables", "apsr", "malesky.csv")
)
