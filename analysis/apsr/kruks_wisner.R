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
set.seed(423436)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: survey outcomes are the women-run-help-desk coefficients in
# Tables 1-3. Administrative outcomes are the two treatment coefficients for
# each outcome in Figure 3. Exact models are in Tables123.do and Figure3.do.
# All tests are treated as two-sided at 5%, matching the reported 95% CIs.
kruks_alpha <- 0.05

# Both datasets cover 180 randomized police stations. Ten stations per look
# balances cluster-level resolution with the thirteen outcome specifications.
kruks_eval_n <- 10
survey_outcomes <- c(
  "hd_atdesk", "hoursopen", "trainingnumber", "hd_room", "hd_outside",
  "toilet", "banner_out", "banner_in", "documentation", "hdfurniture",
  "hditems"
)

survey_findings <- map_dfr(
  survey_outcomes,
  \(outcome) analyze_spec(
    kruks_wisner_survey,
    reformulate(c("women_run", "strat_pca", "district_urban"), response = outcome),
    "women_run",
    paste("Women-run help desk on", outcome),
    "Kruks-Wisner et al. (2026)",
    alpha = kruks_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = kruks_eval_n
  )
)

admin_findings <- bind_rows(
  analyze_spec(
    kruks_wisner_admin,
    endline_cases_against_women ~ regular_women_help_desk + women_run_help_desk +
      baseline_cases_against_women + stratification_score + district_urban + month,
    c("regular_women_help_desk", "women_run_help_desk"),
    c("Regular help desk on cases against women", "Women-run help desk on cases against women"),
    "Kruks-Wisner et al. (2026)",
    cluster = "police_station",
    alpha = kruks_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = kruks_eval_n
  ),
  analyze_spec(
    kruks_wisner_admin,
    endline_cases_by_women ~ regular_women_help_desk + women_run_help_desk +
      baseline_cases_by_women + stratification_score + district_urban + month,
    c("regular_women_help_desk", "women_run_help_desk"),
    c("Regular help desk on cases filed by women", "Women-run help desk on cases filed by women"),
    "Kruks-Wisner et al. (2026)",
    cluster = "police_station",
    alpha = kruks_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = kruks_eval_n
  )
)

kruks_wisner_findings <- bind_rows(survey_findings, admin_findings)
write_csv(kruks_wisner_findings, here("tables", "apsr", "kruks_wisner.csv"))
