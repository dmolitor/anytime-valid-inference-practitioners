library(dplyr)
library(haven)
library(here)
library(usethis)

hobolt <- read_sav(
  here("data-raw", "hobolt_apsr_2024", "experiment-data-replication.sav")
) |>
  mutate(
    party = case_when(
      partyid1 == 1 ~ "Conservative",
      partyid1 == 2 ~ "Labour",
      TRUE ~ NA_character_
    ),
    composition = factor(
      case_when(
        composition == "control" ~ "Non-discussion",
        composition == "mixed" ~ "Mixed group",
        composition %in% c("con", "lab") ~ "Homogeneous group"
      ),
      levels = c("Mixed group", "Homogeneous group", "Non-discussion")
    ),
    affect_treatment = factor(
      case_when(affect == "high" ~ "High Affect", affect == "low" ~ "Low Affect"),
      levels = c("Low Affect", "High Affect")
    ),
    in_thermometer_w1 = case_when(party == "Labour" ~ thermlab, party == "Conservative" ~ thermcon),
    in_thermometer_w2 = case_when(party == "Labour" ~ thermlabW2, party == "Conservative" ~ thermconW2),
    out_thermometer_w1 = case_when(party == "Conservative" ~ thermlab, party == "Labour" ~ thermcon),
    out_thermometer_w2 = case_when(party == "Conservative" ~ thermlabW2, party == "Labour" ~ thermconW2),
    affective_polarization_change =
      (in_thermometer_w2 - out_thermometer_w2) -
      (in_thermometer_w1 - out_thermometer_w1),
    positive_partisanship_change = as.numeric(PIDattachAllW2) - as.numeric(PIDattachAll),
    negative_partisanship_change = as.numeric(PIDNegAllW2) - as.numeric(PIDNegAll),
    positive_traits_change = case_when(
      party == "Labour" ~ as.numeric(PIDLabTraitsW2) - as.numeric(PIDLabTraits),
      party == "Conservative" ~ as.numeric(PIDConTraitsW2) - as.numeric(PIDConTraits)
    ),
    negative_traits_change = case_when(
      party == "Conservative" ~ as.numeric(PIDLabtraitsNegW2) - as.numeric(PIDLabtraitsNeg),
      party == "Labour" ~ as.numeric(PIDContraitsNegW2) - as.numeric(PIDContraitsNeg)
    )
  ) |>
  filter(partyid1 == partyid1W2) |>
  transmute(
    respondent_id = row_number(),
    session = factor(session_code),
    composition,
    affect_treatment,
    affective_polarization_change,
    positive_partisanship_change,
    negative_partisanship_change,
    positive_traits_change,
    negative_traits_change
  )

use_data(hobolt, overwrite = TRUE)
