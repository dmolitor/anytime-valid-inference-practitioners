suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(624839)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all three victim-status differences in Figure 3. The exact
# published benchmarks are 0.051 (response, p = .09), 0.452 (friendliness,
# reported as 0.25 SD, p < .001), and 0.104 (substantiveness, reported as
# 0.11 SD, p = .08). Welch inference in the authors' code is HC2-equivalent.
# Figure 3 explicitly interprets p < 0.10, so alpha = 0.10.
barcelo_outcomes <- c("response", "friendliness", "substantive_response")
barcelo_labels <- c("Response rate", "Friendly response", "Substantive response")

barcelo_findings <- bind_rows(lapply(
  seq_along(barcelo_outcomes),
  \(i) analyze_spec(
    barcelo,
    reformulate("victim", barcelo_outcomes[[i]]),
    "victim",
    barcelo_labels[[i]],
    "Barceló and Vela Barón (2024)",
    vcov_estimator = "HC2",
    alpha = 0.10,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))

write_csv(barcelo_findings, here("tables", "apsr", "barcelo.csv"))
