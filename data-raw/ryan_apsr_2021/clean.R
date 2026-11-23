library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

read_study <- function(file, study) {
  read_tsv(
    here("data-raw", "ryan_apsr_2021", file),
    show_col_types = FALSE
  ) |>
    mutate(study = study)
}

study1 <- read_study("study1.tab", "Study 1") |>
  transmute(
    study, respondent_id = responseid, condition = as.character(cond),
    uncertainty = NA_real_, ad_condition = NA_real_, scandal = NA_real_,
    explicit_wave1 = harper_af, implicit_wave1 = dscore,
    explicit_wave2 = harper_af_w2, implicit_wave2 = dscore_w2
  ) |>
  pivot_longer(starts_with(c("explicit", "implicit")), names_to = "outcome", values_to = "outcome_value")

study3a <- read_study("study3a.tab", "Study 3a") |>
  filter(intl != 3 | is.na(intl)) |>
  transmute(
    study, respondent_id = responseid, condition = as.character(cond),
    uncertainty = unc, ad_condition = NA_real_, scandal = NA_real_,
    explicit = harper_af, implicit = dscore
  ) |>
  pivot_longer(c(explicit, implicit), names_to = "outcome", values_to = "outcome_value")

study3b <- read_study("study3b.tab", "Study 3b") |>
  transmute(
    study, respondent_id = responseid, condition = as.character(cond),
    uncertainty = NA_real_, ad_condition = NA_real_, scandal = NA_real_,
    explicit = harper_af, implicit = dscore
  ) |>
  pivot_longer(c(explicit, implicit), names_to = "outcome", values_to = "outcome_value")

study4 <- read_study("study4.tab", "Study 4") |>
  filter(source != 3) |>
  transmute(
    study, respondent_id = responseid, condition = "1",
    uncertainty = unc, ad_condition = as.numeric(adcond), scandal = as.numeric(scandal),
    explicit = harper_af, implicit = dscore
  ) |>
  pivot_longer(c(explicit, implicit), names_to = "outcome", values_to = "outcome_value")

ryan <- bind_rows(study1, study3a, study3b, study4) |>
  filter(!is.na(outcome_value))

use_data(ryan, overwrite = TRUE)
