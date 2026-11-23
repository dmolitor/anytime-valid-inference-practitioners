suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(306307)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: manuscript Tables 2 and 3. These are the randomized second
# study's OLS estimates for censorship and punishment. The ordered-logit
# outcomes are intentionally excluded because the current anytime-valid
# pipeline is linear. The manuscript uses conventional two-sided alpha = 0.05.
simas_findings <- bind_rows(
  analyze_spec(
    simas,
    censorship ~ out_party_speaker * empathic_concern,
    c("out_party_speaker1", "out_party_speaker1:empathic_concern"),
    c("Table 2: out-party speaker", "Table 2: out-party speaker x empathic concern"),
    "Simas, Clifford, and Kirkland (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    simas,
    punishment ~ out_party_speaker * empathic_concern,
    c("out_party_speaker1", "out_party_speaker1:empathic_concern"),
    c("Table 2 punishment: out-party speaker", "Table 2 punishment: interaction"),
    "Simas, Clifford, and Kirkland (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    simas,
    censorship ~ out_party_speaker * perspective_taking,
    c("out_party_speaker1", "out_party_speaker1:perspective_taking"),
    c("Table 3: out-party speaker", "Table 3: out-party speaker x perspective taking"),
    "Simas, Clifford, and Kirkland (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  ),
  analyze_spec(
    simas,
    punishment ~ out_party_speaker * perspective_taking,
    c("out_party_speaker1", "out_party_speaker1:perspective_taking"),
    c("Table 3 punishment: out-party speaker", "Table 3 punishment: interaction"),
    "Simas, Clifford, and Kirkland (2020)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
)

write_csv(simas_findings, here("tables", "apsr", "simas.csv"))
