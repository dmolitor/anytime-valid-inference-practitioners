library(dplyr)
library(here)

raw_files <- file.path(
  here("data-raw", "schiff_apsr_2025"),
  c(
    "df_clean.rds",
    "df_followup_clean.rds",
    "df_followup2_clean.rds",
    "df_study4_clean.rds",
    "df_study5_clean.rds"
  )
)
raw <- lapply(raw_files, readRDS)

controls <- c(
  "party", "gender", "race", "age", "education", "income", "region",
  "media_literacy", "digital_literacy"
)

single_experiment <- function(data, study_number) {
  data |>
    transmute(
      respondent_id = paste0("study_", study_number, "_", ResponseId),
      study = study_number,
      experiment = 1L,
      media_format = as.character(media_format),
      attentiveness,
      treatment = as.character(alleg_treatment),
      support,
      belief,
      trust,
      across(all_of(controls))
    )
}

schiff <- bind_rows(
  single_experiment(raw[[1]], 1L),
  raw[[2]] |>
    transmute(
      respondent_id = paste0("study_2_", ResponseId),
      study = 2L,
      experiment = 1L,
      media_format = "Text",
      attentiveness,
      treatment = as.character(alleg_treatment_1),
      support = support_exp1,
      belief = belief_exp1,
      trust = trust_exp1,
      across(all_of(controls))
    ),
  raw[[2]] |>
    transmute(
      respondent_id = paste0("study_2_", ResponseId),
      study = 2L,
      experiment = 2L,
      media_format = "Text",
      attentiveness,
      treatment = as.character(alleg_treatment_2),
      support = support_exp2,
      belief = NA_real_,
      trust = NA_real_,
      across(all_of(controls))
    ),
  single_experiment(raw[[3]], 3L),
  single_experiment(raw[[4]], 4L),
  raw[[5]] |>
    transmute(
      respondent_id = paste0("study_5_", ResponseId),
      study = 5L,
      experiment = 1L,
      media_format = "Text",
      attentiveness,
      treatment = as.character(alleg_treatment),
      support,
      belief,
      trust,
      across(all_of(controls))
    )
)

usethis::use_data(schiff, overwrite = TRUE)
