library(dplyr)
library(here)
library(readr)

germany <- read_tsv(
  here("data-raw", "daur_apsr_2025", "Exp_Ger.tab"),
  show_col_types = FALSE
) |>
  mutate(
    across(starts_with("q12_"), ~ na_if(.x, 977)),
    q12_5 = 6 - q12_5,
    q12_7 = 6 - q12_7,
    q12_8 = 6 - q12_8,
    across(starts_with("q12_"), ~ (.x - 1) / 4)
  ) |>
  transmute(
    respondent_id = paste0("Germany_", caseid),
    country = "Germany",
    treatment = recode(
      as.character(splitgroup),
      `2` = "Delegitimation",
      `3` = "No cue",
      `1` = "Legitimation"
    ),
    party_affiliation = NA_character_,
    perceived_legitimacy = rowMeans(pick(q12_8, q12_9), na.rm = TRUE),
    tolerance = rowMeans(pick(q12_2, q12_3, q12_4, q12_5), na.rm = TRUE),
    against_boycott = q12_1,
    minister_acceptance = NA_real_
  )

sweden_raw <- read_tsv(
  here("data-raw", "daur_apsr_2025", "Exp_Swe.tab"),
  show_col_types = FALSE
)

# YouGov stored the no-cue group's outcomes in q6 rather than q5.
for (i in seq_len(13)) {
  outcome <- paste0("q5_", i)
  control_outcome <- paste0("q6_", i)
  no_cue <- sweden_raw$Group_split == 1
  sweden_raw[[outcome]][no_cue] <- sweden_raw[[control_outcome]][no_cue]
}

sweden <- sweden_raw |>
  mutate(
    across(starts_with("q5_"), ~ na_if(.x, 977)),
    q5_1 = 6 - q5_1,
    q5_3 = 6 - q5_3,
    q5_5 = 6 - q5_5,
    q5_8 = 6 - q5_8,
    across(starts_with("q5_"), ~ (.x - 1) / 4)
  ) |>
  transmute(
    respondent_id = paste0("Sweden_", caseid),
    country = "Sweden",
    treatment = recode(
      as.character(Group_split),
      `2` = "Delegitimation",
      `1` = "No cue",
      `3` = "Legitimation",
      `4` = "Legitimation + counter-delegitimation"
    ),
    party_affiliation = factor(
      coalesce(as.character(q3), "9"),
      levels = c(as.character(1:9), "955"),
      labels = c("M", "C", "L", "KD", "MP", "S", "V", "SD", "None", "Other")
    ),
    perceived_legitimacy = rowMeans(pick(q5_3, q5_4), na.rm = TRUE),
    tolerance = rowMeans(pick(q5_5, q5_6, q5_7, q5_8), na.rm = TRUE),
    against_boycott = NA_real_,
    minister_acceptance = q5_1
  )

daur <- bind_rows(germany, sweden) |>
  mutate(
    country = factor(country, levels = c("Germany", "Sweden")),
    party_affiliation = factor(
      party_affiliation,
      levels = c("M", "C", "L", "KD", "MP", "S", "V", "SD", "None", "Other")
    ),
    treatment = factor(
      treatment,
      levels = c(
        "Delegitimation", "No cue", "Legitimation",
        "Legitimation + counter-delegitimation"
      )
    )
  )

usethis::use_data(daur, overwrite = TRUE)
