library(dplyr)
library(here)
library(readr)
library(usethis)

masterson <- read_csv(here("data-raw", "masterson_apsr_2024", "masterson_minimal.csv"), show_col_types = FALSE) |>
  transmute(
    group_id = as.integer(group_number),
    networked = as.numeric(networked),
    dialogue = as.numeric(dialogue),
    unique_resources = as.numeric(unique_resources)
  )

use_data(masterson, overwrite = TRUE)
