suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(580696)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: pooled paired-conjoint AMCEs in Figures 3 and 4. Verify the
# Figure 3 estimates in Supplementary Table N15, pooled-data Politicians and
# Citizens columns, rows Woman politician (.067, .047), Gendered text (.077,
# .056), Man user (.006, .015), and Co-partisan (.001, .006). Verify Figure 4's
# focal interactions in Table N16: Woman politician x gendered text (.085,
# .066) and Woman politician x man user (.052, .031). Both figures report 95%
# CIs, so the aligned threshold is two-sided alpha = 0.05.
eady_main_formula <- toxicity_choice ~ politician_text + user_reply +
  copartisan + user_gender + politician_gender + gendered_text
eady_main_terms <- c(
  "politician_genderWoman politician", "gendered_textGendered text",
  "user_genderMan user", "copartisanCo-partisan"
)
eady_main_labels <- c(
  "Woman politician", "Gendered text", "Man user", "Co-partisan"
)

eady_figure_3 <- bind_rows(lapply(
  c("Politician", "Citizen"),
  \(respondent_type_name) analyze_spec(
    filter(eady, respondent_type == respondent_type_name),
    eady_main_formula,
    eady_main_terms,
    paste("Figure 3", respondent_type_name, eady_main_labels, sep = ": "),
    "Eady and Rasmussen (2025)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
))

eady_interactions <- tibble(
  formula = list(
    update(eady_main_formula, . ~ . + politician_gender:gendered_text),
    update(eady_main_formula, . ~ . + politician_gender:user_gender)
  ),
  term = c(
    "politician_genderWoman politician:gendered_textGendered text",
    "user_genderMan user:politician_genderWoman politician"
  ),
  label = c(
    "Woman politician x gendered text", "Woman politician x man user"
  )
)
eady_figure_4 <- bind_rows(lapply(
  seq_len(nrow(eady_interactions)),
  \(model_index) bind_rows(lapply(
    c("Politician", "Citizen"),
    \(respondent_type_name) analyze_spec(
      filter(eady, respondent_type == respondent_type_name),
      eady_interactions$formula[[model_index]],
      eady_interactions$term[[model_index]],
      paste(
        "Figure 4", respondent_type_name,
        eady_interactions$label[[model_index]], sep = ": "
      ),
      "Eady and Rasmussen (2025)",
      cluster = "respondent_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  ))
))

eady_findings <- bind_rows(eady_figure_3, eady_figure_4)
write_csv(eady_findings, here("tables", "apsr", "eady.csv"))
