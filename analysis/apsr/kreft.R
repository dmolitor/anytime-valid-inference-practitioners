suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(248731)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the three treatment effects in main-text Figure 2 (Study 1)
# and Figure 3 (Study 2), reported as regressions in Appendix Tables A4 and A5.
# In outcome order below, Table A4's information-treatment estimates are
# -0.0219, -0.0353, and -0.0802; Table A5's male-casualty estimates are -0.0587,
# -0.0424, and -0.0977. The authors use Stata's robust VCE (HC1). The figures
# display 95% CIs, so alpha = 0.05.
kreft_outcomes <- c("refugee_support", "aid_support", "perceived_innocence")
kreft_labels <- c("Refugee support", "Aid support", "Perceived innocence")

kreft_findings <- bind_rows(
  lapply(seq_along(kreft_outcomes), \(i) analyze_spec(
    filter(kreft, study == "Study 1"),
    reformulate("information_treatment", kreft_outcomes[[i]]),
    "information_treatment",
    paste("Study 1 information treatment:", kreft_labels[[i]]),
    "Kreft and Agerberg (2024)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )),
  lapply(seq_along(kreft_outcomes), \(i) analyze_spec(
    filter(kreft, study == "Study 2"),
    reformulate(c("male_casualty_treatment", "region", "vignette_type"), kreft_outcomes[[i]]),
    "male_casualty_treatment",
    paste("Study 2 male-casualty treatment:", kreft_labels[[i]]),
    "Kreft and Agerberg (2024)",
    vcov_estimator = "HC1",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  ))
)

write_csv(kreft_findings, here("tables", "apsr", "kreft.csv"))
