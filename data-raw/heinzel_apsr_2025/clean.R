library(dplyr)
library(here)
library(readr)

heinzel <- read_tsv(
  here(
    "data-raw", "heinzel_apsr_2025",
    "Heinzel_Weaver_Jorgensen_24_APSR_survey_data.tab"
  ),
  show_col_types = FALSE
) |>
  select(
    respondent_id, approval, impact, us_board, condi_high, amount_high,
    envisoc_yes, gender_yes, cpia_high, mic, macro, weights_final
  )

usethis::use_data(heinzel, overwrite = TRUE)
