library(dplyr)
library(here)
library(readr)

blankshain <- read_tsv(
  here(
    "data-raw", "blankshain_apsr_2025",
    "Blankshain_Cohn_Lupton_APSR_Replication_Data_Cleaned.tab"
  ),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = ResponseId,
    event = factor(Event),
    actor = factor(case_when(
      Actor == 2 ~ 1L,
      Actor == 3 ~ 2L,
      Actor == 1 ~ 3L,
      Actor == 4 ~ 4L
    )),
    intervention = factor(Intervention),
    armed = factor(Armed),
    approval = AppLevel,
    warmth = Warmth,
    legitimacy = Legitimacy,
    appropriateness = Appropriate,
    effectiveness = Effective,
    confidence = Confidence
  )

usethis::use_data(blankshain, overwrite = TRUE)
