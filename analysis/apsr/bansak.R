suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(455384)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

attribute_terms <- c(
  "defense_cuts", "education_cuts", "welfare_cuts", "public_job_cuts",
  "pension_cuts", "income_tax", "sales_tax", "corporate_tax"
)
attribute_labels <- c(
  defense_cuts = "Defense spending cuts",
  education_cuts = "Education spending cuts",
  welfare_cuts = "Welfare spending cuts",
  public_job_cuts = "Public-sector job cuts",
  pension_cuts = "Pension cuts",
  income_tax = "Income-tax increase",
  sales_tax = "Sales-tax increase",
  corporate_tax = "Corporate-tax increase"
)
conjoint_formula <- reformulate(attribute_terms, response = "support")

# REVIEW TARGET: all 80 AMCEs in main-text Figure 4: five nonreference levels
# for each of eight fiscal-package attributes, estimated jointly and separately
# for Italy and Spain. The official figure4 code uses survey weights and SEs
# clustered by respondent. Figure 4 displays 95% CIs, so alpha = 0.05.
bansak_findings <- bind_rows(lapply(
  split(bansak, bansak$country),
  function(data_country) {
    terms <- setdiff(
      colnames(model.matrix(conjoint_formula, data_country)),
      "(Intercept)"
    )
    variable <- vapply(
      terms,
      function(term) {
        matches <- attribute_terms[startsWith(term, attribute_terms)]
        matches[[which.max(nchar(matches))]]
      },
      character(1)
    )
    levels <- mapply(
      function(term, attribute) trimws(sub(attribute, "", term, fixed = TRUE)),
      terms,
      variable,
      USE.NAMES = FALSE
    )
    country <- as.character(first(data_country$country))

    analyze_spec(
      data_country,
      conjoint_formula,
      terms,
      paste(country, attribute_labels[variable], levels, sep = ": "),
      "Bansak, Bechtel, and Margalit (2021)",
      cluster = "respondent_id",
      weights = "weight",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(
  bansak_findings,
  here("tables", "apsr", "bansak.csv")
)
