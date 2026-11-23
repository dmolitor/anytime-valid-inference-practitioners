library(dplyr)
library(here)
library(readr)

badrinathan <- read_csv(
  here("data-raw", "badrinathan_apsr_2025", "data_final_simplified.csv"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id,
    country = factor(country),
    district = factor(district),
    vignette = factor(vignette_type),
    correction = any_correction,
    police_investigate = any_positionality1,
    police_prosecute = any_positionality2,
    self_vigilantism = support_vigil_self,
    neighbor_vigilantism = support_vigil_neighbors,
    punish_mob
  )

usethis::use_data(badrinathan, overwrite = TRUE)
