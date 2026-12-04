suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(812919)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 1's two weighted list-experiment coefficients (central-
# and local-government trust) and Table 2's two weighted term-limit list-
# experiment coefficients (non-neutral and neutral respondents). They are,
# respectively, 0.767, 0.670, 0.370, and 0.442. The official svy regressions
# use probability weights and two-sided alpha = 0.05.
nicholson_findings <- bind_rows(
  analyze_spec(
    filter(nicholson, central_trust_treatment %in% 0:1),
    central_trust_count ~ central_trust_treatment,
    "central_trust_treatment",
    "Central-government trust list experiment",
    "Nicholson and Huang (2023)",
    weights = "weight",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    filter(nicholson, local_trust_treatment %in% 0:1),
    local_trust_count ~ local_trust_treatment,
    "local_trust_treatment",
    "Local-government trust list experiment",
    "Nicholson and Huang (2023)",
    weights = "weight",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    filter(nicholson, neutral_term_limit == 0),
    term_limit_count ~ term_limit_treatment,
    "term_limit_treatment",
    "Term-limit list experiment: non-neutral respondents",
    "Nicholson and Huang (2023)",
    weights = "weight",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    filter(nicholson, neutral_term_limit == 1),
    term_limit_count ~ term_limit_treatment,
    "term_limit_treatment",
    "Term-limit list experiment: neutral respondents",
    "Nicholson and Huang (2023)",
    weights = "weight",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

write_csv(
  nicholson_findings,
  here("tables", "apsr", "nicholson.csv")
)
