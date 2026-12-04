suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(577541)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figure 4 and Supplementary Table 3 report the conjoint AMCEs.
# The three coefficients below compare community-center, police, and voting
# attributes with the health-clinic reference profile attribute.
# Reported 95% CIs imply two-sided alpha = 0.05; SEs cluster by respondent.
bagdanov_alpha <- 0.05

# The sequential unit is the respondent (1,255 respondent clusters); evaluate
# after every 50 additional respondents while retaining all conjoint tasks.
bagdanov_eval_n <- 50
bagdanov_terms <- c(
  "attributeAttends the municipal community center weekly for Hebrew lessons",
  "attributeHas no problem calling the Israeli police to come solve problems",
  "attributeVotes in every municipal election"
)

bagdanov_findings <- analyze_spec(
  bagdanov,
  legitimacy ~ attribute + name + age + occupation + neighborhood,
  bagdanov_terms,
  c("Community-center attribute", "Police attribute", "Voting attribute"),
  "Bagdanov et al. (2026)",
  cluster = "respondent_id",
  alpha = bagdanov_alpha,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = bagdanov_eval_n
)

write_csv(bagdanov_findings, here("tables", "apsr", "bagdanov.csv"))
