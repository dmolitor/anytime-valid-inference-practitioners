library(dplyr)
library(here)
library(readr)
library(usethis)

haas <- read_csv(
  here("data-raw", "haas_apsr_2024", "DataForAnalysis.csv"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = ID,
    religion = factor(Religion, levels = c(1, 2), labels = c("Hindu", "Muslim")),
    treatment = factor(Treat, levels = c(1, 2, 3), labels = c("Control", "Exclusive", "Inclusive")),
    willingness_to_lead = as.numeric(WillingR)
  )

use_data(haas, overwrite = TRUE)
