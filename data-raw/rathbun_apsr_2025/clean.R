library(dplyr)
library(here)

rathbun <- bind_rows(
  readRDS(
    here("data-raw", "rathbun_apsr_2025", "qualtrics_survey.rds")
  ) |>
    transmute(
      survey = "Qualtrics",
      respondent_id = row_number(),
      support_nuclear_strike = nukes_strike,
      democracy = as.numeric(nukes_regime == "dem"),
      target_race = recode(
        as.character(nukes_race),
        only = "unspecified"
      ),
      high_ethnocentrism = as.numeric(
        ethno_nm_factor > median(ethno_nm_factor)
      )
    ),
  readRDS(
    here("data-raw", "rathbun_apsr_2025", "prolific_survey.rds")
  ) |>
    transmute(
      survey = "Prolific",
      respondent_id = row_number(),
      support_nuclear_strike = nukes_strike,
      democracy = as.numeric(nukes_regime == "dem"),
      target_race = recode(
        as.character(nukes_race),
        only = "unspecified"
      ),
      high_ethnocentrism = as.numeric(
        ethno_bizumic_factor > median(ethno_bizumic_factor)
      )
    )
)

usethis::use_data(rathbun, overwrite = TRUE)
