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
    authority = as.numeric(authority),
    pliability = as.numeric(pliability),
    backlash = as.numeric(backlash),
    rural = as.numeric(rural),
    age = as.numeric(age),
    respondent_gender = as.numeric(gender),
    religion = as.character(religion),
    caste = as.character(caste),
    education = as.character(education),
    prior_vote = as.character(prior_vote),
    knowledge_local_politics = as.numeric(knowledge_local_politics),
    gender_norms = as.numeric(gender_norms)
  )

usethis::use_data(heinze, overwrite = TRUE)
