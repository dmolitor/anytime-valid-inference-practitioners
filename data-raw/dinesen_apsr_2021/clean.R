library(dplyr)
library(here)
library(readxl)
library(usethis)

table1 <- read_excel(here(
  "data-raw", "dinesen_apsr_2021", "main_data_1_excel.xls"
)) |>
  transmute(
    sample = "Table 1",
    response = as.numeric(response),
    minority_name = as.numeric(T_etni),
    vote_cue = as.numeric(T_info),
    minority_politician = as.numeric(Minority_pol),
    seeking_reelection = NA_real_,
    close_previous_election = NA_real_
  )

table2 <- read_excel(here(
  "data-raw", "dinesen_apsr_2021", "main_data_2_excel.xls"
)) |>
  transmute(
    sample = "Table 2",
    response = as.numeric(response),
    minority_name = as.numeric(T_etni),
    vote_cue = as.numeric(T_info),
    minority_politician = 0,
    seeking_reelection = as.numeric(run),
    close_previous_election = as.numeric(closeness_2013_dum)
  )

dinesen <- bind_rows(table1, table2) |>
  group_by(sample) |>
  mutate(respondent_id = row_number(), .before = 1) |>
  ungroup()

use_data(dinesen, overwrite = TRUE)
