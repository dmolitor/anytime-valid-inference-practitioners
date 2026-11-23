library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

swiss <- read_tsv(
  here("data-raw", "pereira_apsr_2021", "swiss_survey.tab"),
  show_col_types = FALSE
) |>
  mutate(respondent_id = row_number())

pereira <- bind_rows(
  swiss |>
    transmute(
      respondent_id, topic = "Self-determination", info, info_self_awareness = infodebias,
      control, own_support = self_own_sup, prediction = selfd_pred,
      majority_correct = as.numeric((self_yes_share > 50) == (selfd_pred > 50))
    ),
  swiss |>
    transmute(
      respondent_id, topic = "Cow horns", info, info_self_awareness = infodebias,
      control, own_support = cow_own_sup, prediction = cow_pred,
      majority_correct = as.numeric((cows_yes_share > 50) == (cow_pred > 50))
    )
) |>
  mutate(topic = factor(topic))

use_data(pereira, overwrite = TRUE)
