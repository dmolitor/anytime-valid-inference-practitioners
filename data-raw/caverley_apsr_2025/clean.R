library(dplyr)
library(here)
library(readr)

caverley <- read_tsv(
  here("data-raw", "caverley_apsr_2025", "Study2.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    woman_candidate = as.numeric(rowSums(across(c(
      fl_10_do_womancombatvetstatement,
      fl_10_do_womanvetnostatement,
      fl_10_do_womannotvetstatement,
      fl_10_do_womannotvetnostatement
    )), na.rm = TRUE) > 0),
    combat_veteran = as.numeric(rowSums(across(c(
      fl_10_do_womancombatvetstatement,
      fl_10_do_womanvetnostatement,
      fl_10_do_manvetstatement,
      fl_10_do_manvetnostatement
    )), na.rm = TRUE) > 0),
    statement = as.numeric(rowSums(across(c(
      fl_10_do_womancombatvetstatement,
      fl_10_do_womannotvetstatement,
      fl_10_do_manvetstatement,
      fl_10_do_mannotvetstatement
    )), na.rm = TRUE) > 0),
    leadership = if_else(woman_candidate == 1, q344, q684),
    policy_support = case_when(
      q64 == 1 & (q277 %in% c(1, 2) | q279 == 1) ~ 1,
      q64 == 2 & (q277 %in% c(1, 2) | q279 == 1) ~ 0,
      q64 == 2 & (q278 %in% c(1, 2) | q279 == 2) ~ 1,
      q64 == 1 & (q278 %in% c(1, 2) | q279 == 2) ~ 0,
      q64 == 2 & q279 == 3 & fl_33_do_republicanprimary == 1 ~ 1,
      q64 == 1 & q279 == 3 & fl_33_do_republicanprimary == 1 ~ 0,
      q64 == 1 & q279 == 3 & fl_33_do_democraticprimary == 1 ~ 1,
      q64 == 2 & q279 == 3 & fl_33_do_democraticprimary == 1 ~ 0
    )
  ) |>
  mutate(
    leadership = if_else(leadership == -99, NA_real_, leadership)
  )

usethis::use_data(caverley, overwrite = TRUE)
