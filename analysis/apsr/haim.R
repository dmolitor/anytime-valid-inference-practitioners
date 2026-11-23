suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(723149)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the six panel-model treatment effects in main-text Figure 1.
# Exact output is Supplementary Table A.5, odd-numbered columns 1, 3, 5, 7, 9,
# and 11. Treatment estimates (SEs), in order, are .21 (.10), .06 (.06), -.06
# (.06), -.12 (.10), .00 (.07), and .12 (.08). Figure 1 and the paper's star
# convention use 90% inference, so the aligned threshold is alpha = 0.10.
haim_pairs <- tibble(
  endline = c(
    "knowledge_endline", "attitude_endline", "trust_endline",
    "empathy_endline", "accountability_endline", "corruption_endline"
  ),
  baseline = c(
    "knowledge_baseline", "attitude_baseline", "trust_baseline",
    "empathy_baseline", "accountability_baseline", "corruption_baseline"
  ),
  label = c(
    "Policy knowledge", "Officer attitudes", "Trust", "Empathy",
    "Accountability", "Corruption tolerance"
  )
)
haim_findings <- bind_rows(lapply(
  seq_len(nrow(haim_pairs)),
  \(index) analyze_spec(
    haim,
    reformulate(
      c("treatment", haim_pairs$baseline[[index]], "missing_baseline", "station", "rank"),
      haim_pairs$endline[[index]]
    ),
    "treatment", haim_pairs$label[[index]], "Haim et al. (2025)",
    cluster = "station", order_cluster = NULL,
    alpha = 0.10,
    counterfactual_alphas = counterfactual_alphas, eval_n = 25
  )
))
write_csv(haim_findings, here("tables", "apsr", "haim.csv"))
