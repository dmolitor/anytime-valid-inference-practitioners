library(dplyr)
library(here)
library(readr)

heinze <- read_csv(
  here("data-raw", "heinze_apsr_2026", "survey_experiment_clean.csv"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    male_leader = as.integer(Male),
    dominant_caste = as.integer(Maratha),
    authority = as.numeric(authority)
  )

usethis::use_data(heinze, overwrite = TRUE)
