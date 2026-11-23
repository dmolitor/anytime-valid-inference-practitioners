library(dplyr)
library(here)
library(readr)
library(tibble)
library(usethis)

raw <- read_tsv(
  here("data-raw", "boittin_apsr_2024", "le_raw_data.tab"),
  show_col_types = FALSE
)

profile_data <- function(iteration, profile, suffix) {
  prefix <- paste0("I_", iteration, "_")
  choice_personal <- raw[[paste0(prefix, "conjoint2_1")]]
  choice_institutional <- raw[[paste0(prefix, "conjoint2_4")]]
  tibble(
    respondent_id = raw$SbjNum,
    personal_preference = as.numeric(choice_personal == profile),
    institutional_preference = as.numeric(choice_institutional == profile),
    gender = raw[[paste0(prefix, "Q_", suffix[[1]])]],
    age = raw[[paste0(prefix, "Q_", suffix[[2]])]],
    caste = raw[[paste0(prefix, "Q_", suffix[[3]])]],
    crime = raw[[paste0(prefix, "Q_", suffix[[4]])]],
    income = raw[[paste0(prefix, "Q_", suffix[[5]])]],
    education = raw[[paste0(prefix, "Q_", suffix[[6]])]]
  )
}

boittin <- bind_rows(
  profile_data(1, 1, c(223, 224, 225, 226, 227, 228)),
  profile_data(1, 2, c(232, 233, 234, 235, 236, 237)),
  profile_data(2, 1, c(223, 224, 225, 226, 227, 228)),
  profile_data(2, 2, c(232, 233, 234, 235, 236, 237))
) |>
  mutate(
    caste = factor(caste, levels = c(3, 1, 2)),
    income = factor(income),
    education = factor(education),
    gender = factor(gender, levels = c(2, 1)),
    age = factor(age),
    crime = factor(crime, levels = c(5, 2, 1, 4, 3, 7, 6))
  )

use_data(boittin, overwrite = TRUE)
