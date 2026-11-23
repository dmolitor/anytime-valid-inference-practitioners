library(dplyr)
library(here)
library(readr)

read_qualtrics_csv <- function(path) {
  read_csv(
    path,
    col_types = cols(.default = col_character()),
    name_repair = "unique",
    show_col_types = FALSE
  ) |>
    slice(-(1:2))
}

numeric_columns <- function(data, columns) {
  data |>
    mutate(across(all_of(columns), as.numeric))
}

study1 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study1.csv")
) |>
  filter(is.na(generic_flag)) |>
  numeric_columns(
    c("pre_measure_1", "pre_certainty_19", "post_outcome_1", "post_certainty_19")
  ) |>
  transmute(
    respondent_id = id,
    information = factor(
      recode(con, `4p` = "Pro", `2p2c` = "Mixed", `4c` = "Con"),
      levels = c("Pro", "Mixed", "Con")
    ),
    motivation = factor(
      recode(condition, accuracy = "Accuracy", directional = "Directional"),
      levels = c("Accuracy", "Directional")
    ),
    pre_attitude_strength = pre_measure_1,
    pre_attitude_certainty = pre_certainty_19,
    attitude_strength = post_outcome_1,
    attitude_certainty = post_certainty_19
  )

study2_wave1 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study2_w1.csv")
) |>
  filter(!duplicated(participantId), as.numeric(Progress) == 100)

study2_wave2 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study2_w2.csv")
) |>
  filter(!duplicated(participantId), as.numeric(Progress) == 100)

study2 <- inner_join(
  study2_wave1,
  study2_wave2,
  by = "participantId",
  suffix = c(".wave1", ".wave2")
) |>
  filter(is.na(generic_flag)) |>
  numeric_columns(
    c(
      "pre_measure_strong_1", "pre_certainty_strong_19", "post_outcome_1",
      paste0("post_certain_multi_S_", 1:7)
    )
  ) |>
  transmute(
    respondent_id = participantId,
    information = factor(
      recode(con, `4p` = "Pro", `2p2c` = "Mixed", `4c` = "Con"),
      levels = c("Pro", "Mixed", "Con")
    ),
    motivation = factor(
      recode(
        condition_strong,
        accuracy = "Accuracy",
        directional = "Directional"
      ),
      levels = c("Accuracy", "Directional")
    ),
    pre_attitude_strength = pre_measure_strong_1,
    pre_attitude_certainty = pre_certainty_strong_19,
    attitude_strength = post_outcome_1,
    attitude_certainty = rowMeans(
      pick(all_of(paste0("post_certain_multi_S_", 1:7))),
      na.rm = TRUE
    )
  )

study3 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study3.csv")
) |>
  filter(
    as.numeric(quality) > 0 | is.na(quality),
    is.na(generic_flag),
    as.Date(StartDate, format = "%m/%d/%Y") >= as.Date("2022-12-12")
  ) |>
  mutate(
    across(
      c(age, education, hhi, ethnicity, political_party),
      ~ na_if(.x, "-3105")
    )
  ) |>
  numeric_columns(
    c(
      "post_outcome_1", paste0("post_certain_multi_", 1:7), "age",
      "education", "hhi", "ethnicity", "political_party", "treatment",
      "ideology"
    )
  ) |>
  transmute(
    respondent_id = ResponseId,
    treatment,
    attitude_strength = post_outcome_1,
    attitude_certainty = rowMeans(
      pick(all_of(paste0("post_certain_multi_", 1:7))),
      na.rm = TRUE
    ),
    age,
    education,
    household_income = hhi,
    ideology,
    white = as.numeric(ethnicity == 1),
    party = political_party
  )

clean_late_study <- function(data, study5 = FALSE) {
  data <- data |>
    filter(
      as.numeric(moderation_failure) == 0,
      is.na(generic_flag),
      !is.na(treatment)
    )
  if (study5) {
    data <- data |>
      filter(DistributionChannel != "preview")
  }

  numeric_names <- c(
    "birthyr", "educ", "income", "ideology...26", "post_outcome_1",
    "post_certainty_19", "pid3", "pidlean", "pidstrength", "treatment",
    paste0("polsoph", 1:5), paste0("participation_", 1:6),
    paste0("abbreviated_pw2p_", 1:8),
    paste0("pw2p_defend_abbrev_", 1:5)
  )
  data <- numeric_columns(data, numeric_names)

  data |>
    mutate(
      political_knowledge = rowMeans(
        cbind(
          as.numeric(polsoph1 == if (study5) 1 else 2),
          as.numeric(polsoph2 == 1),
          as.numeric(grepl("2/3|thirds|67", polsoph3, ignore.case = TRUE)),
          as.numeric(grepl("court|judicial|scotus", polsoph4, ignore.case = TRUE)),
          as.numeric(grepl("vice|vp", polsoph5, ignore.case = TRUE))
        ),
        na.rm = FALSE
      ),
      party = case_when(
        pid3 == 1 & pidstrength == 2 ~ 1,
        pid3 == 1 & pidstrength == 4 ~ 2,
        pid3 == 3 & pidlean == 2 ~ 3,
        pid3 == 3 & pidlean == 3 ~ 4,
        pid3 == 3 & pidlean == 1 ~ 5,
        pid3 == 2 & pidstrength == 4 ~ 6,
        pid3 == 2 & pidstrength == 2 ~ 7,
        TRUE ~ NA_real_
      ),
      political_participation = rowMeans(
        pick(all_of(paste0("participation_", 1:6))),
        na.rm = TRUE
      ),
      attitude_extremity = (
        abbreviated_pw2p_1 + abbreviated_pw2p_2 + abbreviated_pw2p_3 +
          abbreviated_pw2p_4 + abbreviated_pw2p_5 +
          (8 - abbreviated_pw2p_6) + abbreviated_pw2p_7 +
          abbreviated_pw2p_8
      ) / 8,
      attitude_defense = (
        (8 - pw2p_defend_abbrev_1) + pw2p_defend_abbrev_2 +
          (8 - pw2p_defend_abbrev_3) + pw2p_defend_abbrev_4 +
          (8 - pw2p_defend_abbrev_5)
      ) / 5
    ) |>
    transmute(
      respondent_id = coalesce(participantId, ResponseId),
      treatment,
      attitude_extremity,
      attitude_defense,
      pre_attitude_strength = post_outcome_1,
      pre_attitude_certainty = post_certainty_19,
      age = 2023 - birthyr,
      education = educ,
      household_income = income,
      ideology = ideology...26,
      political_participation,
      political_knowledge,
      party
    )
}

study4 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study4.csv")
) |>
  clean_late_study()

study5 <- read_qualtrics_csv(
  here("data-raw", "velez_apsr_2025", "study5.csv")
) |>
  clean_late_study(study5 = TRUE)

velez <- list(
  study1 = study1,
  study2 = study2,
  study3 = study3,
  study4 = study4,
  study5 = study5
)

usethis::use_data(velez, overwrite = TRUE)
