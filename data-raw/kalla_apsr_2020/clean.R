library(dplyr)
library(here)
library(readr)
library(usethis)

immigration_controls <- c(
  "t0_imm_better_worse", "t0_imm_police", "t0_imm_driverslicense",
  "t0_imm_daca", "t0_imm_citizenship", "t0_imm_deportall",
  "t0_imm_attorney", "t0_imm_prej_living", "t0_imm_prej_neighbor",
  "t0_imm_prej_speaking", "t0_imm_prej_workethic", "t0_imm_prej_fit",
  "t0_imm_know", "t0_social_distance_immigrant",
  "t0_therm_illegal_immigrant", "t0_therm_legal_immigrant",
  "t0_college_educ", "t0_asian", "t0_latino", "t0_black", "t0_white",
  "t0_born_in_us", "t0_factor_undoc_immigrant", "t0_factor_lgbt",
  "t0_factor_trump", "vf_age", "vf_voted08", "vf_voted10", "vf_voted12",
  "vf_voted14", "vf_voted16", "vf_female", "site_oc", "site_tn"
)

kalla <- read_csv(
  here("data-raw", "kalla_apsr_2020", "immigration_data.csv"),
  show_col_types = FALSE
) |>
  filter(t0_respondent == 1) |>
  transmute(
    respondent_id = id,
    household_id = hh_id,
    treatment_full = treat_full,
    treatment_abbreviated = treat_mod,
    overall_index = tALL_factor_overall,
    prejudice_index = tALL_factor_prej,
    policy_index = tALL_factor_policy,
    across(all_of(immigration_controls))
  )

use_data(kalla, overwrite = TRUE)
