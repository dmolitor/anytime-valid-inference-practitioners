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
set.seed(756452)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figure 7 and Appendix Table A11. The
# six pooled conjoint attribute coefficients are estimated separately for
# Democratic, Republican, and other respondents, clustering by respondent.
# Reported 95% CIs imply two-sided alpha = 0.05.
clinton_alpha <- 0.05
clinton_eval_n <- 100
clinton_terms <- c(
  "democratic_state", "republican_state", "photo_id", "in_person_early",
  "early_mail", "all_mail"
)
clinton_labels <- c(
  "Democratic state", "Republican state", "Photo ID",
  "In-person early voting", "Early voting by mail", "All-mail voting"
)

clinton_findings <- map_dfr(
  levels(clinton$party),
  \(party_name) analyze_spec(
    filter(clinton, party == party_name),
    reformulate(clinton_terms, response = "confidence"),
    clinton_terms,
    paste(party_name, clinton_labels, sep = ": "),
    "Clinton (2026)",
    cluster = "respondent_id",
    alpha = clinton_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = clinton_eval_n
  )
)

write_csv(clinton_findings, here("tables", "apsr", "clinton.csv"))
