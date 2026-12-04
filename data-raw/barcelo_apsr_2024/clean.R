library(dplyr)
library(here)
library(tibble)
library(usethis)

load(here("data-raw", "barcelo_apsr_2024", "data.rda"))

barcelo <- as_tibble(audit) |>
  transmute(
    victim = as.numeric(victim_conflict),
    response = as.numeric(response),
    friendliness = as.numeric(friendliness),
    substantive_response = as.numeric(substantive)
  )

use_data(barcelo, overwrite = TRUE)
