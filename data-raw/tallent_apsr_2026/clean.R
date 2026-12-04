library(dplyr)
library(here)

tallent <- readRDS(here(
  "data-raw", "tallent_apsr_2026", "study-03-clean-data.rds"
)) |>
  transmute(
    respondent_id = row_number(),
    gender = factor(gender),
    age = age_num,
    urban_rural = factor(urban_rural_cat),
    education = factor(education_cat),
    income,
    ideology,
    government_satisfaction = gov_sati,
    climate_concern,
    car_main_transport,
    weight,
    highway_support = support_highway,
    carbon_tax_support = support_carbon_tax,
    highway_treatment = relevel(factor(treatment_highway), ref = "Control"),
    carbon_tax_treatment = relevel(factor(treatment_carbon_tax), ref = "Control")
  )

usethis::use_data(tallent, overwrite = TRUE)
