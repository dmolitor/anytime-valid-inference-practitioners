library(dplyr)
library(haven)
library(here)
library(tidyr)
library(usethis)

tomz_2020 <- read_dta(
  here("data-raw", "tomz_apsr_2020", "stacked.dta")
) |>
  transmute(
    respondent_id = rid,
    intervention = factor(
      as.numeric(meth),
      levels = c(0, 6, 5, 1, 2, 3, 4),
      labels = c(
        "Stay out", "Endorsement", "Threat", "Give money",
        "Spread truth", "Spread lies", "Hack machines"
      )
    ),
    distrust_results = d_distrust2,
    lose_faith = d_losefaith2,
    avoid_voting = d_abstain2
  ) |>
  pivot_longer(
    c(distrust_results, lose_faith, avoid_voting),
    names_to = "outcome",
    values_to = "outcome_value"
  )

use_data(tomz_2020, overwrite = TRUE)
