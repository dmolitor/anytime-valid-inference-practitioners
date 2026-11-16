library(dplyr)
library(here)
library(purrr)
library(readr)

clayton <- list.files(
  here("data-raw", "clayton_apsr_2026"),
  pattern = "Agg[.]csv$",
  full.names = TRUE
) |>
  map_dfr(\(path) read_csv(path, show_col_types = FALSE)) |>
  transmute(
    respondent_id = row_number(),
    treatment = factor(
      treat,
      levels = c(2, 3, 1),
      labels = c("Gender-balanced", "Quota-elected", "All-male")
    ),
    substantive_legitimacy = as.numeric(SubLegStand),
    procedural_legitimacy = as.numeric(ProLegStand),
    gender = factor(gender),
    left_right = as.numeric(leftright_1),
    country = factor(Country)
  )

usethis::use_data(clayton, overwrite = TRUE)
