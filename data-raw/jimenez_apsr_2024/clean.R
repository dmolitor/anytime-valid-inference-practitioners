library(dplyr)
library(here)
library(readr)
library(usethis)

jimenez <- read_csv(here("data-raw", "jimenez_apsr_2024", "jimenez_minimal.csv"), show_col_types = FALSE) |>
  filter(informed_consent == 1, attention_check1 == 3, attention_check2 == 1) |>
  transmute(
    party = case_when(
      pid_7level %in% 1:3 ~ "Democrat",
      pid_7level == 4 ~ "Independent",
      pid_7level %in% 5:7 ~ "Republican",
      TRUE ~ NA_character_
    ),
    nonwhite = as.numeric(is.na(ethnicity_1)),
    office_treatment = factor(treatment_s1, levels = c("ICE", "Imm Office")),
    office_favorability = as.numeric(response_s1),
    access_treatment = factor(
      treatment_s2_gen,
      levels = c("Control", "Doc Only", "Access Undoc")
    ),
    access_favorability = as.numeric(response_s2_gen)
  )

use_data(jimenez, overwrite = TRUE)
