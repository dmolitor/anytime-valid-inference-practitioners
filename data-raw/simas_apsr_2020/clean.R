library(dplyr)
library(here)
library(readr)
library(usethis)

simas <- read_tsv(
  here("data-raw", "simas_apsr_2020", "study2.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    out_party_speaker = factor(OutSpeaker, levels = c(0, 1)),
    empathic_concern = Concern,
    perspective_taking = Pers,
    censorship = Censor,
    punishment = Punish
  ) |>
  filter(!is.na(out_party_speaker))

use_data(simas, overwrite = TRUE)
