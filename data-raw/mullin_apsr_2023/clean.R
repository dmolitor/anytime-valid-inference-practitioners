library(dplyr)
library(here)
library(readr)

mullin <- read_tsv(
  here(
    "data-raw",
    "mullin_apsr_2023",
    "CivicPulse_Mullin_03_2020_revised20211105_release_water.tab"
  ),
  show_col_types = FALSE,
  na = c("", "NA")
)
names(mullin) <- tolower(names(mullin))

mullin <- mullin |>
  transmute(
    respondent_id = cp_id,
    water_only = buyouts_displayed == 0,
    investment_support = recode(
      water_1,
      "Very unlikely" = 0,
      "Unlikely" = 1,
      "Neither likely nor unlikely" = 2,
      "Likely" = 3,
      "Very likely" = 4,
      .default = NA_real_
    ) / 4,
    news_treatment = recode(
      inthenews,
      "water main breaks featured prominently in the local newspaper." = 1,
      "water main breaks." = 0,
      .default = NA_real_
    ),
    competition = recode(
      electoral_compete,
      "Yes" = 1,
      "No" = 0,
      .default = NA_real_
    ),
    ambition = case_when(
      ambition %in% c(
        "I am actively considering running for elected office.",
        "I am open to the possibility of holding elected office in the future."
      ) ~ 1,
      ambition ==
        "I have no interest in holding elected office at any time in the future." ~ 0,
      TRUE ~ NA_real_
    ),
    democrat = case_when(
      pid == "Democrat" ~ 1,
      pid == "Republican" ~ 0,
      pid %in% c("Independent", "Other") & pid_lean == "Democratic Party" ~ 1,
      pid %in% c("Independent", "Other") ~ 0,
      TRUE ~ NA_real_
    ),
    republican = case_when(
      pid == "Republican" ~ 1,
      pid == "Democrat" ~ 0,
      pid %in% c("Independent", "Other") & pid_lean == "Republican Party" ~ 1,
      pid %in% c("Independent", "Other") ~ 0,
      TRUE ~ NA_real_
    ),
    college_graduate = case_when(
      education %in% c(
        "College graduate",
        "Graduate degree",
        "Some graduate school"
      ) ~ 1,
      education %in% c(
        "High School Graduate",
        "High school graduate",
        "Less than high school",
        "Some college",
        "Technical/trade school"
      ) ~ 0,
      TRUE ~ NA_real_
    ),
    population = (population - 1) / 2,
    county = as.numeric(level == "county")
  ) |>
  filter(water_only) |>
  select(-water_only)

usethis::use_data(mullin, overwrite = TRUE)
