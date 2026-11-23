library(dplyr)
library(here)
library(readr)
library(usethis)

grewal <- read_csv(here("data-raw", "grewal_apsr_2024", "grewal_minimal.csv"), show_col_types = FALSE) |>
  mutate(federal_governorate = factor(fgov)) |>
  select(-fgov)

use_data(grewal, overwrite = TRUE)
