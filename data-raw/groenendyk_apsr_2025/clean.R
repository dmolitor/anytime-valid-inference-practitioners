library(dplyr)
library(here)
library(readr)

groenendyk <- read_csv(
  here("data-raw", "groenendyk_apsr_2025", "Study 3 - Survey Selection 2.csv"),
  show_col_types = FALSE
) |>
  group_by(LocationLatitude, LocationLongitude) |>
  mutate(location_duplicates = n() - 1L) |>
  ungroup() |>
  filter(location_duplicates < 8) |>
  mutate(participation_response = coalesce(control, contentious, respect)) |>
  transmute(
    respondent_id = ResponseId,
    conflict_avoidant = as.numeric(CA == 2),
    treatment = factor(
      case_when(
        !is.na(control) ~ "Control",
        !is.na(contentious) ~ "Contentious",
        !is.na(respect) ~ "Respect"
      ),
      levels = c("Control", "Contentious", "Respect")
    ),
    participated = case_when(
      participation_response == 1 ~ 1,
      participation_response %in% 2:5 ~ 0,
      TRUE ~ NA_real_
    )
  )

usethis::use_data(groenendyk, overwrite = TRUE)
