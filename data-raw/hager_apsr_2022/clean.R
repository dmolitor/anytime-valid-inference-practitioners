library(dplyr)
library(here)
library(readr)
library(usethis)

hager <- read_tsv(
  here("data-raw", "hager_apsr_2022", "erfurt_berlin_merged.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    right_wing_sample = as.numeric(afdsurvey),
    erfurt = as.numeric(erfurt),
    own_protest_high = as.numeric(own_high),
    opposing_protest_high = as.numeric(other_high),
    protest_intention = as.numeric(zintention),
    sent_photo = as.numeric(zsentpicture),
    high_education = as.numeric(high_educ),
    male = as.numeric(male),
    age = as.numeric(age),
    in_town = as.numeric(intown),
    previous_protests = as.numeric(previousprotests),
    efficacy_belief = as.numeric(beliefs_effective),
    expressive_motive = as.numeric(expressive)
  )

use_data(hager, overwrite = TRUE)
