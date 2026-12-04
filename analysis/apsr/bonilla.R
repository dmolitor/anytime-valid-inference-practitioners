suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(909814)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Study 1 only, Figure 1a (approval) and Figure 1b
# (accountability). Do not compare this script with Figures 2-7.
#
# EXACT PAPER CHECK: Supplementary Material Tables C.3 and C.4 report the six
# cell means underlying Figure 1 for each outcome. The rows are Out-party and
# In-party crossed with Broken, Partial, and Kept. The authors' Study 1 analysis
# code immediately follows the figure with all 18 nonredundant pairwise t-tests:
# three promise-outcome contrasts within each partisan condition, plus the
# In-party versus Out-party contrast at each promise outcome, for both panels.
# This script reproduces that complete set of Figure 1 comparisons.
#
# Table C.3 means (approval):
#   Out-party = 0.27, 0.29, 0.27; In-party = 0.48, 0.67, 0.70.
# Table C.4 means (accountability):
#   Out-party = 0.28, 0.44, 0.52; In-party = 0.38, 0.57, 0.74.
# The main-text discussion beneath Figure 1 reports the corresponding Welch
# two-sample tests. HC2 gives the same heteroskedastic standard-error formula
# for each binary comparison. Footnote 11 explicitly says all tests are
# two-tailed, so the anytime-valid analysis uses alpha = 0.05, two-sided.

bonilla_alpha <- 0.05
bonilla_eval_n <- 25
bonilla_outcomes <- c(
  approval = "Figure 1a, approval",
  accountability = "Figure 1b, accountability"
)
bonilla_promise_pairs <- list(
  c("Broken", "Partial"),
  c("Broken", "Kept"),
  c("Partial", "Kept")
)

analyze_bonilla_pair <- function(data, outcome, finding) {
  analyze_spec(
    data,
    reformulate("treated", response = outcome),
    "treated",
    finding,
    "Bonilla (2025)",
    order_cluster = "respondent_id",
    vcov_estimator = "HC2",
    alpha = bonilla_alpha,
    alternative = "two.sided",
    counterfactual_alphas = counterfactual_alphas,
    eval_n = bonilla_eval_n
  )
}

bonilla_promise_findings <- bind_rows(lapply(
  names(bonilla_outcomes),
  function(outcome) {
    bind_rows(lapply(levels(bonilla$copartisan), function(party) {
      bind_rows(lapply(bonilla_promise_pairs, function(pair) {
        data_pair <- bonilla |>
          filter(copartisan == party, promise %in% pair) |>
          mutate(treated = as.integer(promise == pair[[2]]))

        analyze_bonilla_pair(
          data_pair,
          outcome,
          paste0(
            bonilla_outcomes[[outcome]], ": ", party, ", ",
            pair[[2]], " vs. ", pair[[1]]
          )
        )
      }))
    }))
  }
))

bonilla_partisan_findings <- bind_rows(lapply(
  names(bonilla_outcomes),
  function(outcome) {
    bind_rows(lapply(levels(bonilla$promise), function(promise_outcome) {
      data_pair <- bonilla |>
        filter(promise == promise_outcome) |>
        mutate(treated = as.integer(copartisan == "In-party"))

      analyze_bonilla_pair(
        data_pair,
        outcome,
        paste0(
          bonilla_outcomes[[outcome]], ": In-party vs. Out-party, ",
          promise_outcome
        )
      )
    }))
  }
))

bonilla_findings <- bind_rows(
  bonilla_promise_findings,
  bonilla_partisan_findings
)

write_csv(bonilla_findings, here("tables", "apsr", "bonilla.csv"))
