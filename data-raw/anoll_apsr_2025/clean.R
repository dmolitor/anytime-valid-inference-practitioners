library(dplyr)
library(here)
library(readr)

anoll <- read_csv(
  here("data-raw", "anoll_apsr_2025", "ExperimentData.csv"),
  show_col_types = FALSE
) |>
  filter(white == 1) |>
  transmute(
    respondent_id = ResponseId,
    treatment = factor(treatment, levels = c("control", "blm", "political")),
    party = factor(pid3, levels = c("Independents", "Democrats", "Republicans")),
    diverse_book = divbook
  )

usethis::use_data(anoll, overwrite = TRUE)
