library(dplyr)
library(here)
library(readr)

morse <- read_csv(
  here("data-raw", "morse_apsr_2026", "Public_Aug2024.csv"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = ResponseId,
    treatment_expand = relevel(factor(treatment_expand), ref = "control"),
    certainty = as.numeric(certainty),
    outrage = as.numeric(outrage),
    punishment = as.numeric(punish_PC),
    regime_type = factor(regimetype),
    past_behavior = factor(pastbehavior)
  )

usethis::use_data(morse, overwrite = TRUE)
