suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(792974)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the eight unadjusted Study 2 marginal effects plotted in
# Figures 4--7. Verify Figures 4--5 against Supplement Section E.5, especially
# Table E.9, and Figures 6--7 against Section E.7 and the in-text columns of
# Tables E.11--E.12. Each plotted value is a simple effect from an unadjusted
# factorial OLS model. Reparameterizing the same model places each simple effect
# directly on one regression coefficient. The paper reports conventional OLS
# SEs and two-sided tests at alpha = 0.05.
caverley_alpha <- 0.05
caverley_eval_n <- 50
caverley_study <- "Caverley and Krupnikov (2025)"

caverley <- caverley |>
  mutate(
    man_candidate = 1 - woman_candidate,
    non_veteran = 1 - combat_veteran
  )

caverley_findings <- bind_rows(
  analyze_spec(
    caverley,
    leadership ~ combat_veteran * woman_candidate,
    "combat_veteran",
    "Figure 4: Veteran effect on leadership for male candidates",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    leadership ~ combat_veteran * man_candidate,
    "combat_veteran",
    "Figure 4: Veteran effect on leadership for female candidates",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    leadership ~ woman_candidate * combat_veteran,
    "woman_candidate",
    "Figure 5: Woman-candidate effect on leadership for non-veterans",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    leadership ~ woman_candidate * non_veteran,
    "woman_candidate",
    "Figure 5: Woman-candidate effect on leadership for veterans",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    policy_support ~ statement * combat_veteran,
    "statement",
    "Figure 6: Statement effect on policy support for non-veterans",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    policy_support ~ statement * non_veteran,
    "statement",
    "Figure 6: Statement effect on policy support for veterans",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    policy_support ~ statement * woman_candidate,
    "statement",
    "Figure 7: Statement effect on policy support for male candidates",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  ),
  analyze_spec(
    caverley,
    policy_support ~ statement * man_candidate,
    "statement",
    "Figure 7: Statement effect on policy support for female candidates",
    caverley_study,
    vcov_estimator = NULL,
    alpha = caverley_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = caverley_eval_n
  )
)

write_csv(caverley_findings, here("tables", "apsr", "caverley.csv"))
