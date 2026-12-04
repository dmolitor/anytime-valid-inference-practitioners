suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(871602)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figures 1 and 2. For each experiment, report the treatment
# effect separately in Canada and the United States plus the cross-country
# difference-in-differences. The models preserve the randomized magnitude
# conditions and baseline trade preference. The paper uses two-sided alpha =
# 0.05 and conventional homoskedastic ANOVA standard errors.
#
# EXACT PAPER CHECK: Figures 1 and 2 plot the adjusted country-specific effects.
# Appendix Tables B1 and B2 are ANOVA tables, not coefficient tables: their
# `Partial SS` entries are sums of squares and therefore cannot be compared with
# our coefficients. The U.S. x treatment rows do verify the cross-country
# difference-in-differences because each has one degree of freedom, so F = t^2:
# Table B1 reports F = 99.02 and Table B2 reports F = 70.14. The country-specific
# coefficients must be checked against the adjusted differences in Figures 1
# and 2; they are not printed numerically in the appendix.

mutz_canada_reference <- mutz
mutz_us_reference <- mutz |>
  mutate(country = relevel(country, ref = "United States"))

mutz_ethnocentric_findings <- bind_rows(
  analyze_spec(
    mutz_canada_reference,
    trade_support ~ country * ethnocentric_valuation +
      extent * ethnocentric_valuation + trade_preference,
    c(
      "ethnocentric_valuation1",
      "countryUnited States:ethnocentric_valuation1"
    ),
    c(
      "Figure 1: Canada ethnocentric-valuation effect",
      "Figure 1 / Table B1: U.S.-Canada difference-in-differences"
    ),
    "Mutz and Lee (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    mutz_us_reference,
    trade_support ~ country * ethnocentric_valuation +
      extent * ethnocentric_valuation + trade_preference,
    "ethnocentric_valuation1",
    "Figure 1: U.S. ethnocentric-valuation effect",
    "Mutz and Lee (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

mutz_moral_exclusion_findings <- bind_rows(
  analyze_spec(
    mutz_canada_reference,
    trade_support ~ country * moral_exclusion +
      extent * moral_exclusion + trade_preference,
    c(
      "moral_exclusion1",
      "countryUnited States:moral_exclusion1"
    ),
    c(
      "Figure 2: Canada moral-exclusion effect",
      "Figure 2 / Table B2: U.S.-Canada difference-in-differences"
    ),
    "Mutz and Lee (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    mutz_us_reference,
    trade_support ~ country * moral_exclusion +
      extent * moral_exclusion + trade_preference,
    "moral_exclusion1",
    "Figure 2: U.S. moral-exclusion effect",
    "Mutz and Lee (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

mutz_findings <- bind_rows(
  mutz_ethnocentric_findings,
  mutz_moral_exclusion_findings
)

write_csv(mutz_findings, here("tables", "apsr", "mutz.csv"))
