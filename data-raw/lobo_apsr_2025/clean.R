library(dplyr)
library(here)

environment <- new.env()
load(
  here("data-raw", "lobo_apsr_2025", "Fairness_to_Whom_Replication.RData"),
  envir = environment
)

lobo <- environment$data |>
  filter(race < 3, !is.na(V1_supp), !is.na(V1_fair)) |>
  transmute(
    respondent_id = row_number(),
    perceived_fairness = V1_fair,
    equal_treatment = V1_equal,
    favorable_treatment = V1_fav,
    white = as.numeric(race == 1)
  )

usethis::use_data(lobo, overwrite = TRUE)
