library(dplyr)
library(here)
library(readr)

perez <- read_tsv(
  here("data-raw", "perez_apsr_2025", "Asian and Latino Ps.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    sample = if_else(asians == 1, "Asian", "Latino"),
    democrat,
    american_recognition = american,
    panethnic_recognition = ethnic,
    identity_difference = idprior
  )

usethis::use_data(perez, overwrite = TRUE)
