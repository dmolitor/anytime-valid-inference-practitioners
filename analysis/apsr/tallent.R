suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(698040)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 3 treatment effects on support for the highway speed
# limit and carbon tax in Figures 3-4. These are the fully adjusted, weighted
# specifications reported in SI Table 8. Reported 95% CIs imply alpha=.05.
tallent_alpha <- 0.05

# Study 3 has 3,300 individually randomized respondents, so evaluate after
# every 50 respondents for adequate detection-time resolution.
tallent_eval_n <- 50
controls <- c(
  "gender", "age", "urban_rural", "education", "income", "ideology",
  "government_satisfaction", "climate_concern", "car_main_transport"
)
treatment_labels <- c(
  "Costly without symbolic", "Costly plus symbolic", "Pure symbolic",
  "Symbolic without costly"
)
highway_terms <- paste0(
  "highway_treatment",
  c("Costly No Symbolic", "Costly + Symbolic", "Pure Symbolic", "Symbolic No Costly")
)
carbon_terms <- paste0(
  "carbon_tax_treatment",
  c("Costly No Symbolic", "Costly + Symbolic", "Pure Symbolic", "Symbolic No Costly")
)

tallent_findings <- bind_rows(
  analyze_spec(
    tallent,
    reformulate(c("highway_treatment", controls), response = "highway_support"),
    highway_terms,
    paste(treatment_labels, "on highway support"),
    "Tallent et al. (2026)",
    weights = "weight",
    alpha = tallent_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = tallent_eval_n
  ),
  analyze_spec(
    tallent,
    reformulate(c("carbon_tax_treatment", controls), response = "carbon_tax_support"),
    carbon_terms,
    paste(treatment_labels, "on carbon-tax support"),
    "Tallent et al. (2026)",
    weights = "weight",
    alpha = tallent_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = tallent_eval_n
  )
)

write_csv(tallent_findings, here("tables", "apsr", "tallent.csv"))
