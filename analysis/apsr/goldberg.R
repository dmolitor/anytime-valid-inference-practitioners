suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(931218)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: AMCEs in Figure 1, Appendix Table C.1.
# The figure reports 95% CIs: two-sided alpha = .05.
goldberg_formula <- chosen ~ issue + initiative + recruitment + size +
  composition + majority + aim + authorization + favorable_outcome
goldberg_terms <- setdiff(
  colnames(model.matrix(goldberg_formula, goldberg)),
  "(Intercept)"
)
goldberg_eval_n <- 100
goldberg_findings <- analyze_spec(
  goldberg,
  goldberg_formula,
  goldberg_terms,
  paste("Minipublic AMCE", goldberg_terms, sep = ": "),
  "Goldberg et al. (2025)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = goldberg_eval_n
)

write_csv(goldberg_findings, here("tables", "apsr", "goldberg.csv"))
