library(dplyr)
library(here)

clinton <- readRDS(here(
  "data-raw", "clinton_apsr_2026", "Clinton_ConjointData.rds"
)) |>
  transmute(
    respondent_id = ResponseID,
    party = factor(d_pid3_f),
    confidence = as.numeric(confidence_value_binary),
    democratic_state = as.integer(ce_Democrat),
    republican_state = as.integer(ce_Republican),
    photo_id = as.integer(ce_photoid),
    in_person_early = as.integer(ce_inpersonearly),
    early_mail = as.integer(ce_earlymail),
    all_mail = as.integer(ce_allmail)
  ) |>
  filter(if_all(everything(), ~ !is.na(.x)))

usethis::use_data(clinton, overwrite = TRUE)
