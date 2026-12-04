suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(569189)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
kalla_eval_n <- 50

immigration_controls <- c(
  "t0_imm_better_worse", "t0_imm_police", "t0_imm_driverslicense",
  "t0_imm_daca", "t0_imm_citizenship", "t0_imm_deportall",
  "t0_imm_attorney", "t0_imm_prej_living", "t0_imm_prej_neighbor",
  "t0_imm_prej_speaking", "t0_imm_prej_workethic", "t0_imm_prej_fit",
  "t0_imm_know", "t0_social_distance_immigrant",
  "t0_therm_illegal_immigrant", "t0_therm_legal_immigrant",
  "t0_college_educ", "t0_asian", "t0_latino", "t0_black", "t0_white",
  "t0_born_in_us", "t0_factor_undoc_immigrant", "t0_factor_lgbt",
  "t0_factor_trump", "vf_age", "vf_voted08", "vf_voted10", "vf_voted12",
  "vf_voted14", "vf_voted16", "vf_female", "site_oc", "site_tn"
)

# REVIEW TARGET: Experiment 1 pooled, covariate-adjusted results only. Compare
# the three Overall Index estimates to Online Appendix Table OA9, Pooled rows;
# the three Prejudice Index estimates to Table OA10, Pooled rows; and the three
# Policy Index estimates to Table OA11, Pooled rows. Within each outcome, the
# first regression jointly estimates Full vs. Placebo and Abbreviated vs.
# Placebo. Following the authors' code, the second regression drops Placebo and
# estimates Full vs. Abbreviated. All models include the preregistered baseline
# and voter-file covariates and use household-clustered standard errors. The
# paper reports conventional two-sided p-values, so alpha = 0.05.
kalla_outcomes <- c(
  overall_index = "Overall index",
  prejudice_index = "Prejudice index",
  policy_index = "Policy index"
)

kalla_findings <- lapply(
  names(kalla_outcomes),
  \(outcome) {
    outcome_label <- unname(kalla_outcomes[[outcome]])

    bind_rows(
      analyze_spec(
        kalla,
        reformulate(
          c(
            "treatment_full", "treatment_abbreviated",
            immigration_controls
          ),
          response = outcome
        ),
        c("treatment_full", "treatment_abbreviated"),
        c(
          paste0(outcome_label, ": Full vs. Placebo"),
          paste0(outcome_label, ": Abbreviated vs. Placebo")
        ),
        "Kalla and Broockman (2020), Experiment 1",
        cluster = "household_id",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = kalla_eval_n
      ),
      analyze_spec(
        filter(kalla, treatment_full == 1 | treatment_abbreviated == 1),
        reformulate(
          c("treatment_full", immigration_controls),
          response = outcome
        ),
        "treatment_full",
        paste0(outcome_label, ": Full vs. Abbreviated"),
        "Kalla and Broockman (2020), Experiment 1",
        cluster = "household_id",
        alpha = 0.05,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = kalla_eval_n
      )
    )
  }
) |>
  bind_rows()

write_csv(kalla_findings, here("tables", "apsr", "kalla.csv"))
