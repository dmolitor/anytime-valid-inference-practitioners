suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(396638)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 10 substantive framing effects in main-text Table 1. For
# columns 1-4, inspect the Positive and Negative rows: column 1 (-0.025 and
# -0.076), column 2 (0.006 and -0.056), column 3 (-0.018 and -0.074), and
# column 4 (-0.002 and -0.108). For column 5, inspect List x Positive (-0.047)
# and List x Negative (-0.119). Constants and the lower control-list parameters
# in column 5 are not treatment effects and are excluded. Table 1 reports
# conventional IID OLS and significance beginning at p < .10, so alpha = 0.10.
# Appendix Table C2 is a robustness check and is deliberately not substituted
# for these headline models.
buckley_direct_surveys <- c(
  "Levada national, November 2020",
  "POADSRR national, June 2021",
  "RES national, September 2021",
  "POADSRR regional direct, August 2021"
)
buckley_direct_labels <- c(
  "Table 1, column 1: Levada national",
  "Table 1, column 2: POADSRR national",
  "Table 1, column 3: RES national",
  "Table 1, column 4: POADSRR regional"
)

buckley_findings <- bind_rows(
  bind_rows(lapply(
    seq_along(buckley_direct_surveys),
    \(i) analyze_spec(
      filter(buckley, survey == buckley_direct_surveys[[i]]),
      frame_support ~ framing,
      c("framingPositive", "framingNegative"),
      paste(
        buckley_direct_labels[[i]],
        c("positive frame", "negative frame"),
        sep = ": "
      ),
      "Buckley et al. (2024)",
      vcov_estimator = NULL,
      alpha = 0.10,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 100
    )
  )),
  analyze_spec(
    filter(buckley, survey == "POADSRR regional list, August 2021"),
    list_count ~ framing * list_treatment,
    c(
      "framingPositive:list_treatment",
      "framingNegative:list_treatment"
    ),
    c(
      "Table 1, column 5: positive frame: list estimate",
      "Table 1, column 5: negative frame: list estimate"
    ),
    "Buckley et al. (2024)",
    vcov_estimator = NULL,
    alpha = 0.10,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 100
  )
)

write_csv(buckley_findings, here("tables", "apsr", "buckley.csv"))
