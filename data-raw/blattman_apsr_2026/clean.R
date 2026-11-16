library(dplyr)
library(here)
library(readr)

blattman <- read_tsv(
  here(
    "data-raw", "blattman_apsr_2026",
    "baseline_endline_analysis_sec_collapse_for_tables.tab"
  ),
  show_col_types = FALSE
) |>
  transmute(
    sector_id = row_number(),
    treatment = as.integer(treat_real),
    block = factor(block),
    weight = pweight_sector,
    baseline_presence = combo_presence_std_index,
    baseline_governance = combo_governance_std_index,
    baseline_insecurity = how_insecure_std_index,
    baseline_crime = crime_area_std_index,
    state_legitimacy = add_ind_sec_diff_s_legit,
    state_actor_legitimacy = add_ind_sec_state_legit,
    combined_legitimacy = add_ind_sec_combo_legit,
    governance_difference = add_ind_sec_diff_gov,
    mayor_governance = add_ind_sec_mayor_gov,
    combined_governance = add_ind_sec_combo_gov
  )

usethis::use_data(blattman, overwrite = TRUE)
