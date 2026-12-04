library(dplyr)
library(here)
library(readr)
library(usethis)

buckley <- read_csv(here("data-raw", "buckley_apsr_2024", "buckley_minimal.csv"), show_col_types = FALSE) |>
  mutate(
    survey = factor(survey),
    framing = factor(framing, levels = c("Control", "Positive", "Negative"))
  )

use_data(buckley, overwrite = TRUE)
