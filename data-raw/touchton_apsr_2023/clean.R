library(dplyr)
library(here)
library(readr)
library(usethis)

touchton <- read_tsv(
  here(
    "data-raw", "touchton_apsr_2023",
    "Participation and Development Replication Data 1.1.tab"
  ),
  show_col_types = FALSE
) |>
  filter(County == 4) |>
  transmute(
    respondent_id = row_number(),
    treatment_1 = as.numeric(Treatment1),
    treatment_2 = as.numeric(Treatment2),
    opposition_supporter = as.numeric(Oppositionsupporter),
    treatment_1_opposition = as.numeric(InteractionTreatment1OppSupport),
    treatment_2_opposition = as.numeric(InteractionTreatment2OppSupport),
    age = as.numeric(Age),
    gender = as.numeric(Gender),
    cso_leader = as.numeric(CSOleader),
    prior_participation = as.numeric(attendpreviousPBmeeting),
    health_1 = as.numeric(Q22Health),
    education_1 = as.numeric(Q21Edu),
    water_1 = as.numeric(Q24Water),
    roads_1 = as.numeric(Q23Roads),
    health_2 = as.numeric(Q26Health),
    education_2 = as.numeric(Q25Edu),
    water_2 = as.numeric(Q28Water),
    roads_2 = as.numeric(Q27Roads)
  )

use_data(touchton, overwrite = TRUE)
