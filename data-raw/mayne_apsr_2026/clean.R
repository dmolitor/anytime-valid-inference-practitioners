library(dplyr)
library(here)
library(readxl)
library(tidyr)

study_1_raw <- read_excel(
  here("data-raw", "mayne_apsr_2026", "Study 1 Source.xlsx"),
  guess_max = 10000
)

study_1_parts <- list()
part_index <- 1

for (task in 1:3) {
  for (profile in 1:2) {
    for (position in 1:5) {
      attribute_column <- paste0("F", task, position)
      value_column <- paste0("F", task, profile, position)
      voice_column <- paste0("conjoint_", task, "_voice")
      governability_column <- paste0("conjoint_", task, "_gov")
      responsiveness_column <- paste0("conjoint_", task, "_resp")
      preference_column <- paste0("conjoint_", task, "_choice")
      study_1_parts[[part_index]] <- tibble(
        respondent_id = study_1_raw$ResponseId,
        task,
        profile,
        attribute = study_1_raw[[attribute_column]],
        value = study_1_raw[[value_column]],
        voice = if_else(
          is.na(study_1_raw[[voice_column]]),
          NA_real_,
          as.numeric(study_1_raw[[voice_column]] == profile)
        ),
        governability = if_else(
          is.na(study_1_raw[[governability_column]]),
          NA_real_,
          1 - as.numeric(study_1_raw[[governability_column]] == profile)
        ),
        responsiveness = if_else(
          is.na(study_1_raw[[responsiveness_column]]),
          NA_real_,
          as.numeric(study_1_raw[[responsiveness_column]] == profile)
        ),
        overall_preference = if_else(
          is.na(study_1_raw[[preference_column]]),
          NA_real_,
          as.numeric(study_1_raw[[preference_column]] == profile)
        )
      )
      part_index <- part_index + 1
    }
  }
}

mayne_conjoint <- bind_rows(study_1_parts) |>
  mutate(
    attribute = recode(
      attribute,
      "Partisan Support for Reform" = "party_support",
      "Number of Parties with Seats in the House" = "number_parties",
      "Ideological Representation" = "ideological_representation",
      "Ballot Structure" = "ballot_structure",
      "Number of Representatives per House District" = "district_magnitude"
    )
  ) |>
  pivot_wider(names_from = attribute, values_from = value) |>
  filter(if_any(
    c(voice, governability, responsiveness, overall_preference),
    ~ !is.na(.x)
  )) |>
  transmute(
    respondent_id,
    task,
    profile,
    party_support = factor(
      case_when(
        grepl("both", party_support) ~ "Both parties",
        grepl("Democratic Party but not", party_support) ~ "Democrats only",
        TRUE ~ "Republicans only"
      ),
      levels = c("Both parties", "Democrats only", "Republicans only")
    ),
    number_parties = factor(
      number_parties,
      levels = c("Two", "Three", "Five")
    ),
    ideological_representation = factor(
      case_when(
        grepl("IM_0OjvxVJS5b652qq", ideological_representation) ~ "Unimodal",
        grepl("IM_3giQdp3cE7e2EwS", ideological_representation) ~ "Bipolar",
        grepl("IM_cZwpnNA00kJpGOW", ideological_representation) ~ "Flat"
      ),
      levels = c("Unimodal", "Flat", "Bipolar")
    ),
    ballot_structure = factor(
      if_else(
        grepl("ranking", ballot_structure),
        "Rank candidates",
        "Single choice"
      ),
      levels = c("Single choice", "Rank candidates")
    ),
    district_magnitude = factor(
      district_magnitude,
      levels = c("One", "Three", "Five")
    ),
    voice,
    governability,
    responsiveness,
    overall_preference
  )

study_2_raw <- read_excel(
  here("data-raw", "mayne_apsr_2026", "Study 2 Source.xlsx"),
  guess_max = 10000
)

condition_codes <- paste0("FL_", 16:20)
condition_labels <- c(
  "Status quo",
  "Three-party centripetal",
  "Three-party centrifugal",
  "Five-party centripetal",
  "Five-party centrifugal"
)
outcome_columns <- list(
  c("sq_voice", "sq_gov", "sq_resp", "sq_overall"),
  c(
    "thr_p_centrip_voice", "thr_p_centrip_gov",
    "thr_p_centrip_resp", "thr_p_centrip_overal"
  ),
  c(
    "thr_p_centrif_voice", "thr_p_centrif_gov",
    "thr_p_centrif_resp", "thr_p_centrif_overal"
  ),
  c(
    "fv_p_centrip_voice", "fv_p_centrip_gov",
    "fv_p_centrip_resp", "fv_p_centrip_overall"
  ),
  c(
    "fv_p_centrif_voice", "fv_p_centrif_gov",
    "fv_p_centrif_resp", "fv_p_centrif_overall"
  )
)
randomized_order <- strsplit(study_2_raw$FL_10_DO, "[|]")

study_2_parts <- lapply(seq_along(condition_codes), function(index) {
  columns <- outcome_columns[[index]]
  tibble(
    respondent_id = study_2_raw$ResponseId,
    condition = factor(condition_labels[index], levels = condition_labels),
    vignette_order = vapply(
      randomized_order,
      function(order) match(condition_codes[index], order),
      integer(1)
    ),
    gender = factor(study_2_raw$gender),
    age = 2025 - study_2_raw$birth_year,
    education = if_else(
      study_2_raw$educ == 95,
      NA_real_,
      as.numeric(study_2_raw$educ)
    ),
    voice = study_2_raw[[columns[1]]],
    governability = 10 - study_2_raw[[columns[2]]],
    responsiveness = study_2_raw[[columns[3]]],
    overall_preference = study_2_raw[[columns[4]]]
  )
})

mayne <- bind_rows(study_2_parts) |>
  filter(if_any(
    c(voice, governability, responsiveness, overall_preference),
    ~ !is.na(.x)
  ))

usethis::use_data(mayne_conjoint, mayne, overwrite = TRUE)
