suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(purrr)
  library(readr)
  library(tibble)
  suppressMessages({ load_all() })
})
set.seed(788231)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 1 reproduces every Categorization Threat coefficient in
# Appendix Tables C.16-C.23. In the even-numbered tables, compare the
# "Categorization threat" row with control; in the odd-numbered tables, compare
# that row with categorization affirmation.
#
# The paper reports conventional OLS standard errors and 95% confidence
# intervals, implying two-sided alpha = 0.05 and vcov_estimator = NULL.
durso_alpha <- 0.05
durso_eval_n <- 25

durso_study1_specs <- tribble(
  ~outcome, ~label, ~control_table, ~affirmation_table,
  "fa_intervenesyria", "Support intervention in Syria", "C.16", "C.17",
  "fa_interveneukraine", "Support intervention in Ukraine", "C.16", "C.17",
  "fa_israelpalestine", "Support Palestine more than Israel", "C.16", "C.17",
  "fa_patriot", "Patriot Act went too far", "C.16", "C.17",
  "fa_trumpban_courts", "Courts were right to stop Travel Ban", "C.16", "C.17",
  "fa_trumpban_musl", "Travel Ban was to restrict Muslims", "C.16", "C.17",
  "fa_trumpban_security", "Travel Ban was not for national security", "C.16", "C.17",
  "polpart1", "Contact public official", "C.18", "C.19",
  "polpart2", "Sign petition", "C.18", "C.19",
  "polpart3", "Attend protest", "C.18", "C.19",
  "polpart4", "Participate in boycott", "C.18", "C.19",
  "polpart5", "Share political post", "C.18", "C.19",
  "polpart6", "Give money to political cause", "C.18", "C.19",
  "polpart7", "Talk to family/friends about politics", "C.18", "C.19",
  "polpart8", "Work with community to solve political problems", "C.18", "C.19",
  "polpart9a", "Join civic organization with coethnics", "C.18", "C.19",
  "polpart9b", "Join civic organization with coreligionists", "C.18", "C.19",
  "ii_socialservices", "Social security", "C.20", "C.21",
  "ii_environment", "Environment", "C.20", "C.21",
  "ii_economy", "Economy", "C.20", "C.21",
  "ii_covid", "COVID-19", "C.20", "C.21",
  "ii_security", "National security", "C.20", "C.21",
  "ii_immigration", "Immigration", "C.20", "C.21",
  "ii_civilrights", "Civil rights", "C.20", "C.21",
  "efficacy_external_1", "People have the final say in government", "C.22", "C.23",
  "efficacy_external_2", "People like me have no say in government", "C.22", "C.23",
  "efficacy_internal_1", "I am well-qualified to participate in politics", "C.22", "C.23",
  "efficacy_internal_2", "I have a good understanding of politics", "C.22", "C.23"
)

durso_study1 <- filter(durso, study == "Study 1")

durso_study1_findings <- pmap_dfr(
  durso_study1_specs,
  \(outcome, label, control_table, affirmation_table) bind_rows(
    analyze_spec(
      durso_study1,
      reformulate("condition", response = outcome),
      "conditionwithout.mena",
      paste0(
        "Table ", control_table,
        ": Categorization threat vs. control - ", label
      ),
      "Durso et al. (2026), Study 1",
      vcov_estimator = NULL,
      alpha = durso_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = durso_eval_n
    ),
    analyze_spec(
      durso_study1,
      reformulate("categorization_threat", response = outcome),
      "categorization_threat",
      paste0(
        "Table ", affirmation_table,
        ": Categorization threat vs. affirmation - ", label
      ),
      "Durso et al. (2026), Study 1",
      vcov_estimator = NULL,
      alpha = durso_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = durso_eval_n
    )
  )
)

durso_findings <- durso_study1_findings

write_csv(durso_findings, here("tables", "apsr", "durso.csv"))
