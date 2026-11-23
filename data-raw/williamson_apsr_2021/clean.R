library(dplyr)
library(here)
library(readr)
library(usethis)

williamson <- read_tsv(
  here("data-raw", "williamson_apsr_2021", "pooled_analysis_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    experiment = factor(wave),
    family_history_treatment = as.numeric(treatment),
    immigrant_feeling_thermometer = immigrant_therm,
    support_less_restrictive_immigration = not_restrict_immigrant
  )

use_data(williamson, overwrite = TRUE)
