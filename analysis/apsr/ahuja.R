suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(purrr)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(361595)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 1, columns 1-3: knowledge of the parliamentary system,
# presidential system, and women's-representation rule. All three specifications
# control for marital status and number of children.
# Conventional two-sided tests use alpha = 0.05.
ahuja_alpha <- 0.05
ahuja_eval_n <- 25
ahuja_outcomes <- c(
  "knows_mp_system", "knows_president_system", "knows_women_rule"
)

ahuja_findings <- map_dfr(
  ahuja_outcomes,
  \(outcome) analyze_spec(
    ahuja,
    reformulate(c("treatment", "married", "children"), response = outcome),
    "treatment",
    paste("Electoral-rules treatment on", outcome),
    "Ahuja and McClendon (2026)",
    alpha = ahuja_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = ahuja_eval_n
  )
)

write_csv(ahuja_findings, here("tables", "apsr", "ahuja.csv"))
