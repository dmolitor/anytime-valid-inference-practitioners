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

# REVIEW TARGET: Figure 7 and Appendix Table A11. Inspect all six treatment
# coefficients in columns 1-3 (Republican, Democrat, and Other). The authors'
# Table A11 export labels the final three model terms differently from Figure 7:
# ce_inpersonearly is printed as "All Mail Default," ce_earlymail as "Mail by
# Choice," and ce_allmail as "In Person Early." We retain those published table
# labels here so the findings match Table A11 exactly. Standard errors are
# clustered by respondent and the reported tests are two-sided at alpha = 0.05.
clinton_alpha <- 0.05
clinton_eval_n <- 100
clinton_parties <- c("Republican", "Democrat", "Other")
clinton_terms <- c(
  "democratic_state", "republican_state", "photo_id", "in_person_early",
  "early_mail", "all_mail"
)
clinton_labels <- c(
  "Democratic State", "Republican State", "Treat: Photo ID",
  "Treat: All Mail Default", "Treat: Mail by Choice", "Treat: In Person Early"
)
clinton_finding_order <- unlist(map(
  clinton_parties,
  \(party_name) paste(party_name, clinton_labels, sep = ": ")
))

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
) |>
  arrange(match(finding, clinton_finding_order))

write_csv(clinton_findings, here("tables", "apsr", "clinton.csv"))
