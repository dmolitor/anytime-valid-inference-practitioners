library(dplyr)
library(here)

s1 <- readRDS(here("data-raw", "durso_apsr_2026", "rep_s1_cleaned.rds")) |>
  transmute(
    respondent_id = as.character(caseid),
    study = "Study 1",
    categorization_threat = as.integer(categorization_threat),
    foreign_policy = fa_trumpban_security,
    participation = polpart3,
    issue_importance = ii_civilrights
  )

s2 <- readRDS(here("data-raw", "durso_apsr_2026", "rep_s2_cleaned.rds")) |>
  transmute(
    respondent_id = as.character(ResponseID),
    study = "Study 2",
    categorization_threat = as.integer(categorization_threat),
    foreign_policy = fa_trumpban_security,
    participation = pp_boycott,
    issue_importance = ii_mat_6
  )

durso <- bind_rows(s1, s2) |>
  mutate(study = factor(study))

usethis::use_data(durso, overwrite = TRUE)
