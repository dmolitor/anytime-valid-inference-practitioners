library(dplyr)
library(here)
library(readr)
library(usethis)

blair <- read_tsv(
  here("data-raw", "blair_apsr_2022", "data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = surveyid,
    community_id = factor(centercode),
    block = factor(block),
    leader = as.numeric(leader),
    treatment = as.numeric(assigned),
    weight = as.numeric(IPW),
    unresolved_dispute = as.numeric(unresolved_dum),
    violent_dispute = as.numeric(iverb_phys_dum),
    age = as.numeric(age),
    male = as.numeric(male),
    resident = as.numeric(ihresid),
    quality_walls = as.numeric(quality_walls),
    quality_floors = as.numeric(quality_floors),
    preschool = as.numeric(preschool),
    primary_school = as.numeric(primary_school),
    middle_school = as.numeric(middle_school),
    employed = as.numeric(employed),
    population = as.numeric(ipopulation),
    hub_distance = as.numeric(hubdist),
    distance_km = as.numeric(km),
    travel_minutes = as.numeric(minutes)
  )

use_data(blair, overwrite = TRUE)
