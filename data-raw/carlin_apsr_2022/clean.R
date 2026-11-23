library(dplyr)
library(here)
library(readr)
library(usethis)

study_1_2 <- read_tsv(
  here("data-raw", "carlin_apsr_2022", "study1_2.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = as.character(id),
    experiment = if_else(arm %in% c(2, 4), "Study 2", "Study 1"),
    acceptability = na_if(as.numeric(tasa2), 88),
    donation = as.numeric(don1),
    study_information = as.numeric(arm3),
    vague_orders = as.numeric(arm5),
    high_cost = as.numeric(arm6),
    low_education = as.numeric(arm7),
    no_covariates = as.numeric(arm8),
    information = as.numeric(inform),
    prior_above_30 = as.numeric(prior_above),
    learning_treatment = NA_real_,
    expected_use = NA_real_
  )

study_3 <- read_tsv(
  here("data-raw", "carlin_apsr_2022", "study3.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = as.character(id),
    experiment = "Study 3",
    acceptability = NA_real_,
    donation = NA_real_,
    study_information = NA_real_,
    vague_orders = NA_real_,
    high_cost = NA_real_,
    low_education = NA_real_,
    no_covariates = NA_real_,
    information = NA_real_,
    prior_above_30 = NA_real_,
    learning_treatment = as.numeric(study),
    expected_use = as.numeric(avg_use)
  )

carlin <- bind_rows(study_1_2, study_3)

use_data(carlin, overwrite = TRUE)
