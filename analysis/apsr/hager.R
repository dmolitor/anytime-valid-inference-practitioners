suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(551663)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

controls <- c(
  "high_education",
  "male",
  "age",
  "in_town",
  "previous_protests",
  "erfurt",
  "efficacy_belief",
  "expressive_motive"
)

# REVIEW TARGET: every randomized turnout-information coefficient in Table 2
# and the Own Protest High Turnout coefficient in both panels of Table 3. Table
# 2 reports -0.147 (0.062), 0.039 (0.062), 0.172 (0.078), and 0.076 (0.078);
# Table 3 reports -0.085 (0.104) and 0.192 (0.114). The official regressions
# use vce(robust), and the tables mark two-sided p < 0.10 with one star.
hager_findings <- bind_rows(lapply(
  split(hager, hager$right_wing_sample),
  function(data_sample) {
    sample_label <- if (first(data_sample$right_wing_sample) == 1) {
      "Right-wing protest"
    } else {
      "Left-wing counterprotest"
    }

    bind_rows(
      analyze_spec(
        data_sample,
        reformulate(
          c("own_protest_high", "opposing_protest_high", controls),
          "protest_intention"
        ),
        c("own_protest_high", "opposing_protest_high"),
        paste(
          sample_label,
          c("Own protest high turnout", "Opposing protest high turnout"),
          sep = ": "
        ),
        "Hager et al. (2022)",
        vcov_estimator = "HC1",
        alpha = 0.10,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 25
      ),
      analyze_spec(
        filter(data_sample, erfurt == 0),
        reformulate(
          c(
            "own_protest_high", "opposing_protest_high",
            setdiff(controls, "erfurt")
          ),
          "sent_photo"
        ),
        "own_protest_high",
        paste(sample_label, "Sent protest photo", sep = ": "),
        "Hager et al. (2022)",
        vcov_estimator = "HC1",
        alpha = 0.10,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = 25
      )
    )
  }
))

write_csv(
  hager_findings,
  here("tables", "apsr", "hager.csv")
)
