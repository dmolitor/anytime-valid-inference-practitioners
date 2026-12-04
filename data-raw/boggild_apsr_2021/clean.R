library(dplyr)
library(here)
library(readr)
library(usethis)

boggild <- read_tsv(
  here("data-raw", "boggild_apsr_2021", "Dataset1.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    experiment = if_else(exp_quant_freq == 0, "Quantity", "Frequency"),
    transmission_round = factor(round_12),
    self_interest_frame = as.numeric(issue_strategy),
    outcome = if_else(exp_quant_freq == 0, recall_words, article_chosen)
  ) |>
  filter(!is.na(outcome), !is.na(self_interest_frame))

use_data(boggild, overwrite = TRUE)
