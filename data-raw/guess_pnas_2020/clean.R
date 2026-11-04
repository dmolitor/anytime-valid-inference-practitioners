library(dplyr)
library(haven)
library(here)

# U.S. Wave 1
guess_us <- read_dta(here(
  "data-raw", "guess_pnas_2020", "US data",
  "US_data_clean_w1_headline.dta"
)) |>
  transmute(
    respondent_id = as.character(caseid),
    completion_time = endtime,
    treatment = as.integer(tips),
    headline_id = as.integer(dv),
    news_type = case_when(
      fake == 1 ~ "false",
      real == 1 ~ "mainstream",
      TRUE ~ NA_character_
    ),
    perceived_accuracy = as.integer(accuracy)
  ) |>
  filter(!is.na(news_type), !is.na(perceived_accuracy)) |>
  arrange(completion_time, respondent_id, headline_id)

# India online Wave 1
guess_india <- read_dta(here(
  "data-raw", "guess_pnas_2020", "India data", "Data",
  "onlineHA1-onlineHC1_data.dta"
)) |>
  transmute(
    respondent_id = as.character(caseid),
    completion_time = EndDate,
    treatment = as.integer(tips),
    headline_id = as.integer(dv),
    news_type = if_else(false == 1, "false", "mainstream"),
    perceived_accuracy = as.integer(accuracy)
  ) |>
  filter(!is.na(perceived_accuracy)) |>
  arrange(completion_time, respondent_id, headline_id)

usethis::use_data(guess_us, overwrite = TRUE)
usethis::use_data(guess_india, overwrite = TRUE)
