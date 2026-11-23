library(dplyr)
library(here)
library(readr)
library(usethis)

raw_findor <- read_tsv(
  here("data-raw", "findor_apsr_2023", "Study1.tab"),
  show_col_types = FALSE
)

findor <- bind_rows(
  raw_findor |>
    filter(!is.na(E1A) | !is.na(E1B)) |>
    transmute(
      respondent_id = factor(ID),
      experiment = "Community well",
      treatment = as.numeric(!is.na(E1A)),
      outcome = coalesce(as.numeric(E1A), as.numeric(E1B))
    ),
  raw_findor |>
    filter(!is.na(E2A) | !is.na(E2B)) |>
    transmute(
      respondent_id = factor(ID),
      experiment = "Welfare policies",
      treatment = as.numeric(!is.na(E2A)),
      outcome = coalesce(as.numeric(E2A), as.numeric(E2B))
    )
)

use_data(findor, overwrite = TRUE)
