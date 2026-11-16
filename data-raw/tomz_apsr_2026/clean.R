library(dplyr)
library(here)

tomz <- readRDS(here("data-raw", "tomz_apsr_2026", "study1.rds")) |>
  transmute(
    respondent_id = row_number(),
    strike = as.numeric(nukes_strike),
    democracy = relevel(factor(nukes_regime), ref = "nondem"),
    target_race = factor(nukes_race),
    age, gender = factor(gender), race = factor(race),
    education = factor(education), party = factor(pid)
  )

usethis::use_data(tomz, overwrite = TRUE)
