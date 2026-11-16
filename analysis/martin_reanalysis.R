suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(310593)

# REVIEW TARGET: compare the three treatment coefficients with Table 2,
# Panel A (recent official receipt, individual-vendor specification).
# The paper uses two-sided 5% inference; SEs are clustered by market.
martin_alpha <- 0.05

# Treatment was assigned in 32 four-market blocks, so evaluate after every
# four additional market clusters.
martin_eval_n <- 4

martin_findings <- analyze_spec(
  martin,
  recent_receipt ~ bottom_up + top_down + combined + block + enumerator,
  c("bottom_up", "top_down", "combined"),
  c("Bottom-up treatment", "Top-down treatment", "Combined treatment"),
  "Martin et al. (2026)",
  cluster = "market",
  alpha = martin_alpha,
  eval_n = martin_eval_n
)

write_csv(martin_findings, here("tables", "martin_findings.csv"))
