library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

bonilla_2020 <- read_tsv(
  here("data-raw", "bonilla_apsr_2020", "cleaned_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = responseid,
    treatment = factor(
      treat,
      levels = 0:3,
      labels = c("Control", "Nationalist", "Feminist", "LGBT")
    ),
    blm_support = supportR,
    blm_effectiveness = effectR,
    blm_goals = goalsR,
    blm_support_index = scale,
    message_written = messageR,
    ask_for_support = supportask,
    mention_disparities = blackdisparities,
    mention_police = police
  ) |>
  pivot_longer(
    c(
      blm_support,
      blm_effectiveness,
      blm_goals,
      blm_support_index,
      message_written,
      ask_for_support,
      mention_disparities,
      mention_police
    ),
    names_to = "outcome",
    values_to = "outcome_value"
  )

use_data(bonilla_2020, overwrite = TRUE)
