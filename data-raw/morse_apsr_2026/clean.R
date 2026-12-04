library(dplyr)
library(here)
library(readr)

morse <- read_csv(
  here("data-raw", "morse_apsr_2026", "Public_Aug2024.csv"),
  show_col_types = FALSE
) |>
  filter(IOtreatment == 0) |>
  transmute(
    respondent_id = ResponseId,
    treatment = relevel(factor(treatment), ref = "control"),
    certainty = as.numeric(certainty),
    outrage = as.numeric(outrage),
    punishment = as.numeric(punish_mean)
  )

usethis::use_data(morse, overwrite = TRUE)
