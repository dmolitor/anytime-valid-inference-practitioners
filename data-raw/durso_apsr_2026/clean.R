library(dplyr)
library(here)

study1_outcomes <- c(
  "fa_intervenesyria",
  "fa_interveneukraine",
  "fa_israelpalestine",
  "fa_patriot",
  "fa_trumpban_courts",
  "fa_trumpban_musl",
  "fa_trumpban_security",
  "polpart1",
  "polpart2",
  "polpart3",
  "polpart4",
  "polpart5",
  "polpart6",
  "polpart7",
  "polpart8",
  "polpart9a",
  "polpart9b",
  "ii_socialservices",
  "ii_environment",
  "ii_economy",
  "ii_covid",
  "ii_security",
  "ii_immigration",
  "ii_civilrights",
  "efficacy_external_1",
  "efficacy_external_2",
  "efficacy_internal_1",
  "efficacy_internal_2"
)

s1 <- readRDS(here("data-raw", "durso_apsr_2026", "rep_s1_cleaned.rds")) |>
  transmute(
    respondent_id = as.character(caseid),
    study = "Study 1",
    condition = condition.,
    categorization_threat = as.integer(categorization_threat),
    across(all_of(study1_outcomes), as.numeric)
  )

s2 <- readRDS(here("data-raw", "durso_apsr_2026", "rep_s2_cleaned.rds")) |>
  transmute(
    respondent_id = as.character(ResponseID),
    study = "Study 2",
    condition = factor(NA_character_, levels = levels(s1$condition)),
    categorization_threat = as.integer(categorization_threat),
    fa_trumpban_security = as.numeric(fa_trumpban_security),
    pp_boycott = as.numeric(pp_boycott),
    ii_mat_6 = as.numeric(ii_mat_6)
  )

durso <- bind_rows(s1, s2) |>
  mutate(study = factor(study))

usethis::use_data(durso, overwrite = TRUE)
