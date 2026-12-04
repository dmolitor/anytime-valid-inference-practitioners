library(dplyr)
library(here)
library(readr)
library(usethis)

study_1 <- read_tsv(here("data-raw", "kreft_apsr_2024", "study_1.tsv"), show_col_types = FALSE) |>
  transmute(
    study = "Study 1",
    information_treatment = as.numeric(infotreatment),
    male_casualty_treatment = NA_real_,
    region = NA_character_,
    vignette_type = NA_character_,
    refugee_support = as.numeric(refugees_us),
    aid_support = as.numeric(aid_us),
    perceived_innocence = as.numeric(innocent)
  )

study_2 <- read_tsv(here("data-raw", "kreft_apsr_2024", "study_2.tsv"), show_col_types = FALSE) |>
  transmute(
    study = "Study 2",
    information_treatment = NA_real_,
    male_casualty_treatment = as.numeric(gender_experiment),
    region = as.character(region),
    vignette_type = as.character(type),
    refugee_support = as.numeric(refugees),
    aid_support = as.numeric(aid),
    perceived_innocence = as.numeric(innocent)
  )

kreft <- bind_rows(study_1, study_2) |>
  mutate(region = factor(region), vignette_type = factor(vignette_type))
use_data(kreft, overwrite = TRUE)
