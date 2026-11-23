suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(313264)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# Construct the centered, treatment-interacted stratum indicators used by the
# published Lin estimator. This keeps the primary estimator itself rather than
# substituting the unadjusted appendix specification.
prepare_lin_model <- function(data, treatment_terms) {
  data <- droplevels(data)
  adjustment <- model.matrix(~ stratum, data)[, -1, drop = FALSE]
  adjustment <- sweep(adjustment, 2, colMeans(adjustment), "-")
  colnames(adjustment) <- paste0("stratum_", seq_len(ncol(adjustment)))
  adjustment <- as.data.frame(adjustment)
  data <- bind_cols(select(data, -stratum), adjustment)
  adjustment_terms <- names(adjustment)
  formula_terms <- c(
    treatment_terms,
    adjustment_terms,
    as.vector(outer(treatment_terms, adjustment_terms, paste, sep = ":"))
  )
  list(data = data, formula = reformulate(formula_terms, "response"))
}

# REVIEW TARGET: all coefficients in main-text Figure 2 (European-court
# disagreement) and Figure 4 (case outcome): three outcomes x three retained
# vignettes in each figure, or 18 findings total. See Appendix Tables E1 and E5. 
# The official code fits estimatr::lm_lin(..., covariates = ~ stratum), whose
# HC2 Lin estimator is reproduced below. Both figures use 95% CIs, so alpha = 0.05 is two-sided.
madsen_findings <- bind_rows(lapply(
  split(madsen, interaction(madsen$vignette, madsen$outcome, drop = TRUE)),
  function(data_panel) {
    panel_name <- paste(
      first(data_panel$vignette),
      recode(
        first(data_panel$outcome),
        agree_with_decision = "Agree with decision",
        implement_decision = "Implement decision",
        accept_court_authority = "Accept European-court authority"
      ),
      sep = ": "
    )

    deference_terms <- "disagreement"
    if (n_distinct(data_panel$no_court) > 1) {
      deference_terms <- c(deference_terms, "no_court")
    }
    deference_model <- prepare_lin_model(data_panel, deference_terms)
    outcome_model <- prepare_lin_model(data_panel, "case_outcome")

    bind_rows(
      analyze_spec(
        deference_model$data,
        deference_model$formula,
        "disagreement",
        paste(panel_name, "European court disagrees", sep = ": "),
        "Madsen et al. (2022)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 100
      ),
      analyze_spec(
        outcome_model$data,
        outcome_model$formula,
        "case_outcome",
        paste(panel_name, "Applicant-favorable outcome", sep = ": "),
        "Madsen et al. (2022)",
        vcov_estimator = "HC2",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 100
      )
    )
  }
))

write_csv(
  madsen_findings,
  here("tables", "apsr", "madsen.csv")
)
