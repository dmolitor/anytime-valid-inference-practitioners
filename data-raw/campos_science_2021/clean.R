library(dplyr)
library(haven)
library(here)

campos_mercade <- read_dta(here(
  "data-raw", "campos_science_2021", "data_analysis", "data_analysis.dta"
)) |>
  filter(already_vacced == 0, !is.na(intention1)) |>
  transmute(
    # Relative survey-participation day; larger dist_datamerge values indicate
    # earlier participation because every value is measured from the same
    # administrative-record linkage date.
    survey_day = as.integer(max(dist_datamerge) - dist_datamerge + 1),

    # Experimental conditions. Control observations have control == 1 and
    # zero for each of the five treatment indicators.
    control = as.integer(control),
    monetary_incentive = as.integer(treat_pay),
    social_impact_nudge = as.integer(treat_soc),
    argument_nudge = as.integer(treat_arg),
    information_nudge = as.integer(treat_info),
    no_reminders = as.integer(treat_min),
    pooled_nudge = as.integer(nudge),

    # Binary outcomes are coded as 0/1.
    vaccination_uptake = as.numeric(vaccinated) / 100,
    vaccination_intention = as.numeric(intention1) / 100,
    appointment_link_click = if_else(
      treat_min == 1,
      NA_real_,
      as.numeric(clicked)
    ),

    # Preregistered controls used for the adjusted estimates in Figures 2-3.
    female = as.integer(female),
    age_group = factor(as.integer(age_band)),
    region = factor(as.integer(region)),
    covid_risk_group = as.integer(covid1_2),
    civil_status = as_factor(civilstatus),
    has_children = as.integer(haschildren),
    education = as_factor(education),
    occupation = as_factor(occupation),
    mother_birth_region = as_factor(mother),
    father_birth_region = as_factor(father),
    monthly_income_sek = factor(
      as.integer(income),
      levels = c(
        2500, 7500, 12500, 17500, 22500, 27500,
        32500, 37500, 42500, 47500, 52500, 60000
      ),
      labels = c(
        "0-5,000", "5,001-10,000", "10,001-15,000", "15,001-20,000",
        "20,001-25,000", "25,001-30,000", "30,001-35,000",
        "35,001-40,000", "40,001-45,000", "45,001-50,000",
        "50,001-55,000", "More than 55,000"
      )
    )
  ) |>
  arrange(survey_day)

usethis::use_data(campos_mercade, overwrite = TRUE)
