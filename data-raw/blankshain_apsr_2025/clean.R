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
    actor = factor(Actor),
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
