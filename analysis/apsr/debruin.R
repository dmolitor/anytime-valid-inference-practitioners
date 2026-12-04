suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(334589)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: every AMCE in the two panels of main-text Figure 2. Exact
# regression output is in Supplementary Table A4: column 1 is forced choice
# and column 2 is the negativity rating. For example, Medicine is -.082 (.009)
# and -.138 (.025), Consults with leaders is -.060 (.008) and -.142 (.021),
# and Little violence is -.131 (.007) and -.262 (.019). The table uses 95%
# inference, hence two-sided alpha = 0.05.
debruin_formula <- judged_worse ~ goods + rules + support + punishment + ideology
debruin_terms <- setdiff(
  colnames(model.matrix(debruin_formula, debruin)), "(Intercept)"
)
debruin_findings <- bind_rows(
  analyze_spec(
    debruin, debruin_formula, debruin_terms,
    paste("Figure 2 forced choice", debruin_terms, sep = ": "),
    "De Bruin et al. (2025)", cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas, eval_n = 50
  ),
  analyze_spec(
    debruin, update(debruin_formula, negativity ~ .), debruin_terms,
    paste("Figure 2 negativity rating", debruin_terms, sep = ": "),
    "De Bruin et al. (2025)", cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas, eval_n = 50
  )
)
write_csv(debruin_findings, here("tables", "apsr", "debruin.csv"))
