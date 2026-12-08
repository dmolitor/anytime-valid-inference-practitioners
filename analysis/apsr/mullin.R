suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(458740)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Main-text Figure 1, complete-case points. The overall estimate
# is Model (2) and the four competition/ambition marginal effects are Model (5)
# in Appendix Table A4. Figure 1 also displays multiple-imputation estimates;
# those are not reanalyzed because repeating outcome-informed imputation at each
# sequential look is outside the supported estimator. The complete-case points
# are explicitly co-primary in Figure 1 and use HC2 robust standard errors.
# The figure reports 95% CIs, so the reanalysis uses alpha = 0.05.
mullin_alpha <- 0.05
mullin_eval_n <- 50
mullin_model_5_variables <- c(
  "competition",
  "ambition",
  "democrat",
  "republican",
  "college_graduate",
  "population",
  "county"
)

mullin_model_5 <- mullin |>
  filter(
    if_all(
      all_of(c("investment_support", "news_treatment", mullin_model_5_variables)),
      ~ !is.na(.x)
    )
  )

center_mullin_data <- function(data, focal_variable, focal_value) {
  for (variable in mullin_model_5_variables) {
    center <- if (variable == focal_variable) {
      focal_value
    } else {
      mean(data[[variable]])
    }
    data[[paste0(variable, "_centered")]] <- data[[variable]] - center
  }
  data
}

mullin_model_5_formula <- investment_support ~ news_treatment * (
  competition_centered +
    ambition_centered +
    democrat_centered +
    republican_centered +
    college_graduate_centered +
    population_centered +
    county_centered
)

mullin_findings <- bind_rows(
  analyze_spec(
    mullin,
    investment_support ~ news_treatment + democrat + republican +
      college_graduate + population + county,
    "news_treatment",
    "Figure 1: Overall effect of news coverage",
    "Mullin and Hansen (2023)",
    vcov_estimator = "HC2",
    alpha = mullin_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = mullin_eval_n
  ),
  analyze_spec(
    center_mullin_data(mullin_model_5, "competition", 0),
    mullin_model_5_formula,
    "news_treatment",
    "Figure 1: News coverage without electoral competition",
    "Mullin and Hansen (2023)",
    vcov_estimator = "HC2",
    alpha = mullin_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = mullin_eval_n
  ),
  analyze_spec(
    center_mullin_data(mullin_model_5, "competition", 1),
    mullin_model_5_formula,
    "news_treatment",
    "Figure 1: News coverage with electoral competition",
    "Mullin and Hansen (2023)",
    vcov_estimator = "HC2",
    alpha = mullin_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = mullin_eval_n
  ),
  analyze_spec(
    center_mullin_data(mullin_model_5, "ambition", 0),
    mullin_model_5_formula,
    "news_treatment",
    "Figure 1: News coverage among non-ambitious officials",
    "Mullin and Hansen (2023)",
    vcov_estimator = "HC2",
    alpha = mullin_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = mullin_eval_n
  ),
  analyze_spec(
    center_mullin_data(mullin_model_5, "ambition", 1),
    mullin_model_5_formula,
    "news_treatment",
    "Figure 1: News coverage among ambitious officials",
    "Mullin and Hansen (2023)",
    vcov_estimator = "HC2",
    alpha = mullin_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = mullin_eval_n
  )
)

write_csv(mullin_findings, here("tables", "apsr", "mullin.csv"))
