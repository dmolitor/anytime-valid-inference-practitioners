library(dplyr)
library(haven)
library(here)
library(purrr)

goldberg <- c(
  "conjointdata_long_FIN_select.sav",
  "conjointdata_long_IRE_select.sav",
  "conjointdata_long_USA_select.sav"
) |>
  map_dfr(\(file) read_sav(here("data-raw", "goldberg_apsr_2025", file))) |>
  transmute(
    respondent_id = paste(country, respondent_id, sep = "-"),
    chosen,
    issue = factor(issue),
    initiative = factor(initiative),
    recruitment = factor(recruitment),
    size = factor(size),
    composition = factor(composition),
    majority = factor(majority),
    aim = factor(aim),
    authorization = factor(authorization),
    favorable_outcome = outcome.fav
  )

usethis::use_data(goldberg, overwrite = TRUE)
