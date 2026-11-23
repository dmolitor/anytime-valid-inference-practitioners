library(dplyr)
library(here)
library(readr)
library(usethis)

bush <- read_tsv(
  here("data-raw", "bush_apsr_2024", "Replication_Expert.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = factor(ResponseId),
    democratic = as.numeric(dv_dem_m),
    selected_for_aid = as.numeric(dv_aid_m),
    income = factor(income),
    region = factor(region),
    opposition = factor(opp),
    women_economic_rights = factor(womenecon),
    gender_quota = factor(quota),
    corruption = factor(corr)
  )

use_data(bush, overwrite = TRUE)
