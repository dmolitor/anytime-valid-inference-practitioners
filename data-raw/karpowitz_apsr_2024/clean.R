library(dplyr)
library(here)
library(readr)
library(usethis)

karpowitz <- read_csv(here("data-raw", "karpowitz_apsr_2024", "karpowitz_minimal.csv"), show_col_types = FALSE) |>
  transmute(
    respondent_id = as.character(caseid),
    likeability_difference = as.numeric(diff_like),
    competence_difference = as.numeric(diff_comp),
    profile = factor(profile2),
    year = factor(year),
    primary = factor(
      primary,
      levels = c(1, 2),
      labels = c("Republican", "Democratic")
    )
  )

use_data(karpowitz, overwrite = TRUE)
