suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(308792)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the complete headline regressions in main-text Tables 4 and 5
# (also underlying Figures 4 and 5). In Table 4, read the five nonconstant rows:
# Latino categorization .162 (.120), American categorization .083 (.123),
# identity prioritization .302 (.045), Latino x prioritization -.250 (.067),
# and American x prioritization -.320 (.070). In Table 5, the corresponding
# Asian-sample estimates are Asian categorization -.089 (.116), American
# categorization .106 (.118), identity prioritization .267 (.051), Asian x
# prioritization -.021 (.072), and American x prioritization -.215 (.080).
# The authors use robust SEs and conventional two-sided tests, so alpha = 0.05.
perez_formula <- democrat ~ panethnic_recognition + american_recognition +
  identity_difference + panethnic_recognition:identity_difference +
  american_recognition:identity_difference
perez_terms <- setdiff(colnames(model.matrix(perez_formula, perez)), "(Intercept)")
perez_findings <- bind_rows(lapply(
  c("Latino", "Asian"),
  \(sample_name) analyze_spec(
    filter(perez, sample == sample_name),
    perez_formula,
    perez_terms,
    paste0(
      sample_name,
      " respondents: ",
      c(
        paste(sample_name, "categorization"),
        "American categorization",
        "Identity prioritization",
        paste(sample_name, "categorization x identity prioritization"),
        "American categorization x identity prioritization"
      )
    ),
    "Perez et al. (2025)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))
write_csv(perez_findings, here("tables", "apsr", "perez.csv"))
