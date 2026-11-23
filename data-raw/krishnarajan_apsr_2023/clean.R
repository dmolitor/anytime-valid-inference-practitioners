library(dplyr)
library(here)
library(readr)
library(usethis)

krishnarajan <- read_tsv(
  here("data-raw", "krishnarajan_apsr_2023", "data_1.tab"),
  quote = "",
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = factor(respondent_id),
    democratic_perception = as.numeric(dem),
    left_right = as.numeric(left_right),
    regular_right = as.numeric(treat == 2),
    undemocratic_left = as.numeric(treat == 3),
    undemocratic_right = as.numeric(treat == 4)
  )

use_data(krishnarajan, overwrite = TRUE)
