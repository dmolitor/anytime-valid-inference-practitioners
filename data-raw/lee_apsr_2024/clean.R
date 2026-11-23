library(dplyr)
library(here)
library(readr)
library(usethis)

agreement_score <- function(x) {
  case_match(
    x,
    "Strongly disagree" ~ 1,
    "Somewhat disagree" ~ 2,
    "Neither agree nor disagree" ~ 3,
    "Somewhat agree" ~ 4,
    "Strongly agree" ~ 5,
    .default = NA_real_
  )
}

lee <- read_tsv(
  here("data-raw", "lee_apsr_2024", "surveyone.tab"),
  show_col_types = FALSE
) |>
  slice(-c(1, 2)) |>
  mutate(
    beneficiary = factor(
      case_match(
        beneficiary,
        "Alaskan residents" ~ "Alaskans",
        "all Americans" ~ "Americans",
        "employees of Occidental Oil" ~ "Oil company employees",
        .default = NA_character_
      ),
      levels = c("Americans", "Alaskans", "Oil company employees")
    ),
    benefit_type = factor(
      if_else(
        benefit_short %in% c(
          "Security benefit for Alaskan residents (Increased protection)",
          "Security benefit for all Americans (Increased protection)",
          "Security benefit for employees of Occidental Oil (Increased protection)"
        ),
        "Security",
        "Economic"
      ),
      levels = c("Security", "Economic")
    ),
    military_support = case_match(
      milop,
      "Disapprove strongly" ~ 1,
      "Disapprove" ~ 2,
      "Neither approve nor disapprove" ~ 3,
      "Approve" ~ 4,
      "Approve strongly" ~ 5,
      .default = 3
    ),
    tax_willingness = case_match(
      Tax,
      "Very unwilling" ~ 1,
      "Somewhat unwilling" ~ 2,
      "Somewhat willing" ~ 3,
      "Very willing" ~ 4,
      .default = NA_real_
    )
  ) |>
  transmute(
    respondent_id = ResponseId,
    beneficiary,
    benefit_type,
    benefit_to_us = agreement_score(Benefit_US),
    national_interest = agreement_score(Ownership_10),
    military_support,
    national_pride = agreement_score(Ownership_5),
    personal_care = agreement_score(Ownership_13),
    tax_willingness
  )

use_data(lee, overwrite = TRUE)
