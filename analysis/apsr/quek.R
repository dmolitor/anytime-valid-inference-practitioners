suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(2853)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the eight comparisons supporting the paper's headline claims:
# low-cost versus costless and high-cost versus costless within each of the four
# signaling experiments. In mechanism order below, the pairs are -0.428/0.852,
# -0.274/0.455, -0.146/0.352, and 0.931/1.843. The official code uses separate
# equal-variance Stata t tests for each comparison; each two-group OLS model
# below is exactly equivalent. Tests are two-sided at alpha = 0.05.
quek_findings <- bind_rows(lapply(
  split(quek, quek$mechanism),
  function(data_mechanism) {
    mechanism <- as.character(first(data_mechanism$mechanism))
    bind_rows(lapply(c("Low cost", "High cost"), function(comparison) {
      data_comparison <- data_mechanism |>
        filter(cost %in% c("Costless", comparison)) |>
        droplevels()
      term <- paste0("cost", comparison)
      analyze_spec(
        data_comparison,
        credibility ~ cost,
        term,
        paste(mechanism, paste(comparison, "versus costless"), sep = ": "),
        "Quek (2021)",
        vcov_estimator = NULL,
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 25
      )
    }))
  }
))

write_csv(
  quek_findings,
  here("tables", "apsr", "quek.csv")
)
