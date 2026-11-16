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
set.seed(149582)

# REVIEW TARGET: Table 1, columns 1-3: knowledge of the parliamentary system,
# presidential system, and women's-representation rule. All three specifications
# control for marital status and number of children.
# Conventional two-sided tests use alpha = 0.05.
ahuja_alpha <- 0.05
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
    eval_n = 25
  )
)

write_csv(ahuja_findings, here("tables", "ahuja_findings.csv"))
