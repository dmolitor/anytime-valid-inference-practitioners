library(dplyr)
library(here)
library(readr)

kruks_wisner_survey <- read_tsv(
  here("data-raw", "kruks_wisner_apsr_2026", "hdo_survey.tab"),
  show_col_types = FALSE
) |>
  mutate(
    respondent_id = row_number(),
    women_run = as.integer(women_run),
    district_urban = factor(dist_urban)
  ) |>
  select(
    respondent_id, women_run, strat_pca, district_urban,
    HD_atdesk, hoursOpen, trainingNumber, HD_room, HD_outside, toilet,
    banner_out, banner_in, documentation, HDfurniture, HDitems
  ) |>
  rename_with(tolower)

kruks_wisner_admin <- read_tsv(
  here("data-raw", "kruks_wisner_apsr_2026", "admin_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    police_station = factor(ps_code),
    district_urban = factor(dist_urban),
    stratification_score = strat_pca,
    month = factor(month),
    regular_women_help_desk = as.integer(regular_whd),
    women_run_help_desk = as.integer(women_whd),
    baseline_cases_against_women = b_fir_caw_count,
    baseline_cases_by_women = b_fir_bywomen_count,
    endline_cases_against_women = e_fir_caw_count,
    endline_cases_by_women = e_fir_bywomen_count
  )

usethis::use_data(kruks_wisner_survey, kruks_wisner_admin, overwrite = TRUE)
