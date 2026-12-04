library(dplyr)
library(here)
library(readr)
library(usethis)

sheffer <- read_csv(
  here("data-raw", "sheffer_apsr_2023", "ug_replication_data.csv"),
  show_col_types = FALSE
) |>
  filter(pol == 1) |>
  transmute(
    respondent_id = row_number(),
    proposal = as.numeric(ug_propose),
    demand = as.numeric(ug_accept),
    copartisan = as.numeric(ug_p2_copartisan),
    politician_counterpart = as.numeric(ug_p2_politician),
    proposed_first = as.numeric(ug_propose_first),
    country = factor(country)
  )

use_data(sheffer, overwrite = TRUE)
