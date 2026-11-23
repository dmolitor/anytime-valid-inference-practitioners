library(dplyr)
library(here)
library(readr)
library(usethis)

interest_scale <- c(
  "Not at all interested" = 1,
  "Not at all  interested" = 1,
  "Not very  interested" = 2,
  "Somewhat interested" = 3,
  "Very interested" = 4
)
agreement_scale <- c(
  "Strongly disagree" = 1,
  "Disagree" = 2,
  "Agree" = 3,
  "Strongly agree" = 4
)
ambition_scale <- c(
  "It is something I am unlikely to do." = 1,
  "I would not rule it out forever, but I currently have no interest." = 2,
  "It is something I might undertake if the opportunity presented itself." = 3,
  "It is something I definitely would like to undertake in the future." = 4
)

clayton_2023 <- read_csv(
  here("data-raw", "clayton_apsr_2023", "Dynata.csv"),
  show_col_types = FALSE
) |>
  filter(
    gender == "Woman",
    grepl("_energy", Treatments_DO) |
      (
        grepl("_repro", Treatments_DO) &
          !man_check_pol %in% c(
            "Renewable energy", "Immigration reform",
            "No policy area in particular"
          )
      )
  ) |>
  transmute(
    respondent_id = row_number(),
    all_male_panel = as.numeric(grepl("^amp_", Treatments_DO)),
    reproductive_policy = as.numeric(grepl("_repro", Treatments_DO)),
    race_interest = unname(interest_scale[race_interest]),
    ambition_pre = unname(ambition_scale[amb_pre]),
    ambition_post = unname(ambition_scale[amb_post]),
    clicked_out = as.numeric(clicked_out),
    efficacy = unname(agreement_scale[efficacy])
  )

use_data(clayton_2023, overwrite = TRUE)
