library(dplyr)
library(here)
library(readr)

haim <- read_tsv(
  here("data-raw", "haim_apsr_2025", "POLICE_wide.tab"),
  show_col_types = FALSE
) |>
  transmute(
    officer_id = tracker,
    station = factor(station_m),
    rank = factor(rank_m_spo),
    treatment = Z_pop_assign,
    missing_baseline = miss_bline,
    knowledge_endline = top4match_pnplgu_e,
    knowledge_baseline = top4match_pnplgu_m,
    attitude_endline = officer_attitude_idx_e,
    attitude_baseline = officer_attitude_idx_m,
    trust_endline = trust_idx_e,
    trust_baseline = trust_idx_m,
    empathy_endline = empathy_idx_e,
    empathy_baseline = empathy_idx_m,
    accountability_endline = accountability_idx_e,
    accountability_baseline = accountability_idx_m,
    corruption_endline = corrupt_idx_e,
    corruption_baseline = corrupt_idx_m
  )

usethis::use_data(haim, overwrite = TRUE)
