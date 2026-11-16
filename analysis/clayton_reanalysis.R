suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(584318)

# REVIEW TARGET: the two quota-penalty coefficients below correspond to the
# quota-elected versus gender-balanced comparisons in Figure 3. Confirm exact
# regression estimates against Supplementary Information Tables SI.10-SI.11.
# The paper reports conventional two-sided 5% tests, so alpha = 0.05.
clayton_alpha <- 0.05

clayton_findings <- bind_rows(
  analyze_spec(
    clayton,
    substantive_legitimacy ~ treatment + gender + left_right + country,
    "treatmentQuota-elected",
    "Quota penalty on substantive legitimacy",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    eval_n = 100
  ),
  analyze_spec(
    clayton,
    procedural_legitimacy ~ treatment + gender + left_right + country,
    "treatmentQuota-elected",
    "Quota penalty on procedural legitimacy",
    "Clayton et al. (2026)",
    alpha = clayton_alpha,
    eval_n = 100
  )
)

write_csv(clayton_findings, here("tables", "clayton_findings.csv"))
