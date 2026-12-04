library(dplyr)
library(here)
library(readr)
library(usethis)

parse_thermometer <- function(x) {
  x <- as.character(x)
  as.numeric(if_else(
    x %in% c("don't know", "skipped"),
    "50",
    x
  ))
}

tyler <- read_csv(
  here("data-raw", "tyler_apsr_2024", "STAN0158_OUTPUT.csv"),
  show_col_types = FALSE
) |>
  filter(consent == 1, !is.na(weight)) |>
  mutate(
    treatment = as.numeric(political_treatment_cond == 2),
    strong_partisan = as.numeric(pid7_nonpol %in% c(1, 7) | pid7_pol %in% c(1, 7)),
    party = case_when(
      pid7 %in% 1:3 ~ "Democrat",
      pid7 %in% 5:7 ~ "Republican"
    ),
    democratic_thermometer = parse_thermometer(if_else(treatment == 1, q46_5, q12_5)),
    republican_thermometer = parse_thermometer(if_else(treatment == 1, q46_6, q12_6)),
    affective_polarization = case_when(
      party == "Democrat" ~ democratic_thermometer - republican_thermometer,
      party == "Republican" ~ republican_thermometer - democratic_thermometer
    )
  ) |>
  transmute(
    respondent_id = caseid,
    weight = as.numeric(weight),
    treatment,
    strong_partisan,
    affective_polarization
  )

use_data(tyler, overwrite = TRUE)
