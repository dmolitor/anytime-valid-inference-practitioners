suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(817953)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the two unadjusted "RCT: DiM" estimates from the survey
# experiment. The figure uses 95% CIs, so alpha = 0.05. The authors estimate
# these models with estimatr::lm_robust(), whose default is HC2.
#
# EXACT PAPER CHECK:
# - Affective polarization: main-text Figure 6 is the clearest graphical check.
#   For an exact numerical check, use Supplementary Table B1, Model 3, `treat`:
#   -2.1 (3.0), or -2.1437 (3.0394) before the table's one-decimal rounding.
#   The same point also appears in Supplementary Figure B2's left panel as
#   "RCT: DiM."
# - Strong partisan identification is not displayed in main-text Figure 6. Use
#   Supplementary Figure B2's right panel ("RCT: DiM") and Supplementary Table
#   B1, Model 1, `treat`: 0.0 (0.0) after the table's aggressive one-decimal
#   rounding, or 0.0181 (0.0367) at full precision.
#
# IMPORTANT DATA NOTE: the Dataverse deposit contains both the original CSV and
# a separate SPSS-derived table. The authors' replication script explicitly
# reads STAN0158_OUTPUT.csv. Using the SPSS-derived table incorrectly changes
# the affective-polarization estimate to -7.6638.
tyler_findings <- bind_rows(
  analyze_spec(
    tyler,
    strong_partisan ~ treatment,
    "treatment",
    "Strong partisan identification",
    "Tyler and Iyengar (2024)",
    weights = "weight",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  ),
  analyze_spec(
    tyler,
    affective_polarization ~ treatment,
    "treatment",
    "Affective polarization",
    "Tyler and Iyengar (2024)",
    weights = "weight",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
)

write_csv(tyler_findings, here("tables", "apsr", "tyler.csv"))
