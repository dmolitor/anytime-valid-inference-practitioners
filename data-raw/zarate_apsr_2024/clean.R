library(dplyr)
library(here)
library(readr)
library(usethis)

rescale_unit <- function(x) {
  (x - min(x, na.rm = TRUE)) / (max(x, na.rm = TRUE) - min(x, na.rm = TRUE))
}

study1 <- read_csv(
  here("data-raw", "zarate_apsr_2024", "Spanish_appeals_prolific_latino_full.csv"),
  show_col_types = FALSE
) |>
  slice(-1) |>
  mutate(
    across(c(Q34:Q37, Q43:Q46), as.numeric),
    treatment = case_when(
      as.numeric(Q10...27) == 1 ~ 1,
      as.numeric(Q16) == 1 ~ 2,
      as.numeric(Q22) == 1 ~ 3,
      as.numeric(Q13) == 1 ~ 4,
      as.numeric(Q19) == 1 ~ 5,
      as.numeric(Q25) == 1 ~ 6,
      TRUE ~ NA_real_
    ),
    candidate_race = factor(
      if_else(treatment <= 3, "Anglo candidate", "Hispanic candidate"),
      levels = c("Anglo candidate", "Hispanic candidate")
    ),
    language = factor(
      case_when(
        treatment %in% c(1, 4) ~ "English",
        treatment %in% c(2, 5) ~ "Non-native Spanish",
        treatment %in% c(3, 6) ~ "Spanish"
      ),
      levels = c("English", "Non-native Spanish", "Spanish")
    ),
    vote = 6 - rowSums(pick(Q34, Q43), na.rm = TRUE),
    trust = 6 - rowSums(pick(Q35, Q44), na.rm = TRUE),
    like = 6 - rowSums(pick(Q36, Q45), na.rm = TRUE),
    represented = 6 - rowSums(pick(Q37, Q46), na.rm = TRUE),
    candidate_evaluation = rescale_unit(vote + trust + like + represented)
  ) |>
  filter(!is.na(treatment)) |>
  transmute(
    respondent_id = PROLIFIC_PID,
    study = "Study 1",
    candidate_race,
    language,
    candidate_evaluation
  )

study2 <- read_csv(
  here("data-raw", "zarate_apsr_2024", "lucid_hispanic_completes.csv"),
  show_col_types = FALSE
) |>
  mutate(
    across(c(vote, like, trust, represented), as.numeric),
    across(c(vote, like, trust, represented), ~ if_else(.x == -99, NA_real_, .x)),
    like = 6 - like,
    represented = 6 - represented,
    candidate_race = factor(
      race_treatment,
      levels = c("white", "Latino"),
      labels = c("Anglo candidate", "Hispanic candidate")
    ),
    language = factor(
      language_treatment,
      levels = c("english", "medspan", "span"),
      labels = c("English", "Non-native Spanish", "Spanish")
    ),
    candidate_evaluation = rescale_unit(vote + like + trust + represented)
  ) |>
  transmute(
    respondent_id = ResponseId,
    study = "Study 2",
    candidate_race,
    language,
    candidate_evaluation
  )

zarate <- bind_rows(study1, study2)

use_data(zarate, overwrite = TRUE)
