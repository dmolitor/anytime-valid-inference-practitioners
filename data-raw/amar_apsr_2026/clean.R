library(dplyr)
library(here)

amar <- readRDS(here("data-raw", "amar_apsr_2026", "merged.rds")) |>
  transmute(
    respondent_id = row_number(),
    classroom = factor(village),
    library = factor(library_spillover_pre),
    treatment = as.integer(treatment == "Media Literacy"),
    awareness,
    accuracy_discernment,
    sharing_discernment,
    health_preferences,
    source_discernment,
    engagement_attitude,
    engagement_behavior
  )

usethis::use_data(amar, overwrite = TRUE)
