library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

karim_raw <- read_csv(
  here("data-raw", "karim_apsr_2020", "raw_data.csv"),
  show_col_types = FALSE,
  name_repair = "unique"
)
names(karim_raw) <- make.names(names(karim_raw), unique = TRUE)

binary_agree <- function(x) {
  case_when(
    x %in% c(1, 2) ~ 0,
    x %in% c(3, 4) ~ 1,
    TRUE ~ NA_real_
  )
}

binary_first <- function(x) {
  case_when(
    x == 1 ~ 1,
    x %in% 2:7 ~ 0,
    TRUE ~ NA_real_
  )
}

karim <- karim_raw |>
  filter(treatment %in% c(1, 2, 33)) |>
  transmute(
    respondent_id = hcode,
    neighborhood_id = interaction(ecode, vcode, drop = TRUE),
    treatment = factor(
      treatment,
      levels = c(33, 1, 2),
      labels = c("Control", "Male police", "Female police")
    ),
    traditional_leadership = trsditional.leadership,
    land,
    christian = religion == 1,
    household_size = hhnumber,
    police_security = binary_first(halala) + binary_first(mobviolence),
    police_abusive = binary_agree(lnpsteal) + binary_agree(causeproblem) +
      binary_agree(likecriminals) + binary_agree(corrupt) +
      binary_agree(discriminate),
    police_effective = binary_agree(norouge) + binary_agree(feelsafer) +
      binary_agree(lesscrime) + binary_agree(catchcriminal) +
      binary_agree(arrestme)
  ) |>
  pivot_longer(
    c(police_security, police_abusive, police_effective),
    names_to = "outcome",
    values_to = "outcome_value"
  )

use_data(karim, overwrite = TRUE)
