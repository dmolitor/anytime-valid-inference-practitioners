library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

peyton_raw <- read_tsv(
  here("data-raw", "peyton_apsr_2020", "combined_trust.tab"),
  show_col_types = FALSE
) |>
  mutate(
    study_group = if_else(study_type == "NFL", "Placebo", "Corruption"),
    treatment = case_when(
      Z == "Corrupt" ~ 0,
      Z == "Placebo" ~ 0.5,
      Z == "Honest" ~ 1
    )
  )

peyton <- peyton_raw |>
  group_by(study_group) |>
  mutate(
    trust_government = fmptrust_index / sd(fmptrust_index[Z == "Placebo"], na.rm = TRUE),
    redistribution = fedspend_index / sd(fedspend_index[Z == "Placebo"], na.rm = TRUE)
  ) |>
  ungroup() |>
  transmute(
    respondent_id = row_number(),
    study_group,
    experiment = factor(experiment),
    treatment,
    weight = wts,
    party_id = dem_pid3,
    age = dem_age,
    female = dem_female,
    college = dem_college,
    employed = dem_work,
    income = dem_income,
    white = dem_white,
    ideology = dem_ideo5,
    trust_government,
    redistribution
  ) |>
  pivot_longer(
    c(trust_government, redistribution),
    names_to = "outcome",
    values_to = "outcome_value"
  )

use_data(peyton, overwrite = TRUE)
