suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(675478)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the subgroup ATEs in Figures 4 (UK) and 7 (Spain). The UK
# estimates are -0.056 (pro-immigrant) and 0.097 (anti-immigrant); the weighted
# Spain estimates are 0.111 and 0.103. APSR's subsequent correction confirms
# these point estimates but, with robust SEs, no longer marks the Spain anti-
# immigrant estimate significant. The figures explicitly mark p < 0.10.
turnbull_specs <- tibble(
  country = c("United Kingdom", "United Kingdom", "Spain", "Spain"),
  pro_immigrant = c(1, 0, 1, 0),
  finding = c(
    "United Kingdom: pro-immigrant voters",
    "United Kingdom: anti-immigrant voters",
    "Spain: pro-immigrant voters",
    "Spain: anti-immigrant voters"
  )
)

turnbull_dugarte_findings <- bind_rows(lapply(
  seq_len(nrow(turnbull_specs)),
  \(i) {
    data_i <- filter(
      turnbull_dugarte,
      country == turnbull_specs$country[[i]],
      pro_immigrant == turnbull_specs$pro_immigrant[[i]]
    )
    analyze_spec(
      data_i,
      support ~ treatment,
      "treatment",
      turnbull_specs$finding[[i]],
      "Turnbull-Dugarte et al. (2024)",
      weights = if (turnbull_specs$country[[i]] == "Spain") "weight" else NULL,
      vcov_estimator = "HC1",
      alpha = 0.10,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(
  turnbull_dugarte_findings,
  here("tables", "apsr", "turnbull_dugarte.csv")
)
