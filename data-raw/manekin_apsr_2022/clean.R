library(dplyr)
library(here)
library(usethis)

load(here("data-raw", "manekin_apsr_2022", "us_survey_wave1.rdata"))
load(here("data-raw", "manekin_apsr_2022", "isr_survey_wave1.rdata"))
load(here("data-raw", "manekin_apsr_2022", "us_survey_wave2.rdata"))
load(here("data-raw", "manekin_apsr_2022", "isr_survey_wave2.rdata"))

clean_wave <- function(data, country) {
  country_name <- country
  identity_labels <- if (country_name == "United States") {
    c("White", "Black")
  } else {
    c("White", "Ethiopian", "Arab")
  }
  data |>
    transmute(
      respondent_id = row_number(),
      country = country_name,
      weight = as.numeric(weight),
      tactic = factor(
        tactic,
        levels = 0:2,
        labels = c("March", "Traffic shutdown", "Property destruction")
      ),
      protester_identity = factor(
        identity_protesters,
        levels = seq_along(identity_labels) - 1,
        labels = identity_labels
      ),
      perceived_violence = as.numeric(scale(degree_violence)),
      police_action = as.numeric(scale(police_action_required)),
      recalled_violence = as.numeric(scale(recall_violence2))
    )
}

manekin <- bind_rows(
  clean_wave(us_survey_wave1, "United States"),
  clean_wave(isr_survey_wave1, "Israel")
)

use_data(manekin, overwrite = TRUE)

clean_wave2 <- function(data, country) {
  country_name <- country
  identity_labels <- if (country_name == "United States") {
    c("White", "Black")
  } else {
    c("White", "Ethiopian", "Arab")
  }
  identity_assignment <- if (country_name == "United States") {
    data$black
  } else {
    data$identity_protesters
  }

  data |>
    transmute(
      respondent_id = as.character(ResponseId),
      country = country_name,
      protester_identity = factor(
        identity_assignment,
        levels = seq_along(identity_labels) - 1,
        labels = identity_labels
      ),
      protest_goal = factor(
        group_goal,
        levels = 0:1,
        labels = c("General", "Minority group")
      ),
      commitment_to_nonviolence = factor(
        commitment,
        levels = 0:1,
        labels = c("No", "Yes")
      ),
      perceived_violence = as.numeric(degree_violence),
      recalled_violence = as.numeric(recall_violence2),
      police_action = as.numeric(police_action_required)
    )
}

manekin_study2 <- bind_rows(
  clean_wave2(us_survey_wave2, "United States"),
  clean_wave2(isr_survey_wave2, "Israel")
)

use_data(manekin_study2, overwrite = TRUE)
