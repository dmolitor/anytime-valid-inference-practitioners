suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(452342)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Table 1, columns 1-3, and Table 3, column 1, for women
# respondents. Replicate all three randomized coefficients (All-Male Panel,
# Reproductive Policy, and their interaction) for hypothetical-race interest,
# post-treatment ambition, click-through, and external efficacy. The official
# code uses lm() with conventional OLS SEs; the tables explicitly use a
# two-sided alpha = 0.10 star threshold.
women_outcomes <- c(
  race_interest = "Interest in hypothetical race",
  ambition_post = "Post-treatment ambition",
  clicked_out = "Clicked for more information",
  efficacy = "External efficacy"
)

clayton_2023_findings <- bind_rows(lapply(
  names(women_outcomes),
  \(outcome) {
    controls <- if (outcome == "ambition_post") "ambition_pre" else character()
    analyze_spec(
      clayton_2023,
      reformulate(
        c(
          controls, "all_male_panel", "reproductive_policy",
          "all_male_panel:reproductive_policy"
        ),
        outcome
      ),
      c(
        "all_male_panel", "reproductive_policy",
        "all_male_panel:reproductive_policy"
      ),
      paste(
        women_outcomes[[outcome]],
        c("All-male panel", "Reproductive policy", "Panel x policy"),
        sep = ": "
      ),
      "Clayton, O'Brien, and Piscopo (2023)",
      vcov_estimator = NULL,
      alpha = 0.10,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  }
))

write_csv(
  clayton_2023_findings,
  here("tables", "apsr", "clayton_2023.csv")
)
