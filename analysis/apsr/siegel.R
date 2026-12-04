suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(836513)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figure 2's four Twitter follow-up panels and Figure 6's three
# combined-rating panels. These are the full primary unadjusted OLS
# specifications from the field and survey experiments. The figures display
# 90% and 95% intervals; rejection is aligned to the conventional outer,
# two-sided alpha = 0.05 level.
# IMPORTANT REPLICATION DETAIL: In the authors' survey_analysis.R, the
# unadjusted User Rating model reported in Figure 6 and Appendix Table A22 is
# `lm(combined1 ~ treatment)`, repeating the Tweet Rating outcome, rather than
# `lm(combined2 ~ treatment)`. Preserve the correctly constructed user-rating
# variable in the packaged data, but reproduce the published specification
# here so that its coefficients and standard errors match the paper exactly.
siegel_analysis <- bind_rows(
  filter(siegel, experiment != "Survey" | outcome != "user_rating"),
  filter(siegel, experiment == "Survey", outcome == "tweet_rating") |>
    mutate(outcome = "user_rating")
)

siegel_findings <- bind_rows(lapply(
  split(
    siegel_analysis,
    interaction(siegel_analysis$experiment, siegel_analysis$outcome, drop = TRUE)
  ),
  function(data_panel) {
    experiment <- first(data_panel$experiment)
    outcome <- first(data_panel$outcome)
    data_panel <- droplevels(data_panel)
    terms <- grep(
      "^treatment",
      colnames(model.matrix(outcome_value ~ treatment, data_panel)),
      value = TRUE
    )
    analyze_spec(
      data_panel,
      outcome_value ~ treatment,
      terms,
      paste(experiment, gsub("_", " ", outcome), sub("^treatment", "", terms), sep = ": "),
      "Siegel and Badaan (2020)",
      vcov_estimator = NULL,
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 50
    )
  }
))

write_csv(siegel_findings, here("tables", "apsr", "siegel.csv"))
