library(dplyr)
library(here)
library(readr)
library(usethis)

thorson <- read_tsv(
  here("data-raw", "thorson_apsr_2023", "refugee_data.tab"),
  show_col_types = FALSE
) |>
  filter(
    q50_1 == 1,
    q50_2 == 1,
    is.na(q50_3),
    is.na(q50_4),
    is.na(q50_5)
  ) |>
  transmute(
    respondent_id = factor(id),
    condition = as.numeric(condition),
    policy_questions = as.numeric(condition == 1),
    policy_information = as.numeric(condition == 2),
    outcome_questions = as.numeric(condition == 3),
    outcome_information = as.numeric(condition == 4),
    policy_support = rowMeans(cbind(
      q99_1, q99_2, q99_3, 6 - q99_4, 6 - q99_5
    ), na.rm = FALSE),
    admission_support = rowMeans(cbind(
      29 - q40, 29 - q76, 29 - q48
    ), na.rm = FALSE),
    democrat = as.numeric(q5 == 1),
    republican = as.numeric(q5 == 2),
    political_interest = 5 - as.numeric(q10),
    education = case_when(
      education == 1 ~ 1,
      education %in% 2:5 ~ 2,
      education == 6 ~ 3,
      education %in% 7:8 ~ 4,
      TRUE ~ NA_real_
    ),
    female = as.numeric(gender == 2),
    foreign_born_parent = as.numeric(q8),
    white = as.numeric(ethnicity == 1)
  )

use_data(thorson, overwrite = TRUE)
