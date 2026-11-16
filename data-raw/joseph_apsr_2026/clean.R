library(dplyr)
library(here)
library(readxl)
library(tidyr)

read_study <- function(path, study, offset = 0L) {
  read_excel(path) |>
    mutate(
      respondent_id = offset + row_number(),
      study = factor(study),
      agreement = as.integer(group %in% c(1, 2)),
      incumbent = as.integer(group %in% c(1, 3))
    ) |>
    select(
      respondent_id, study, agreement, incumbent,
      starts_with("SLE")
    ) |>
    pivot_longer(
      starts_with("SLE"),
      names_to = "outcome",
      values_to = "value"
    )
}

s1 <- read_study(
  here("data-raw", "joseph_apsr_2026", "milexp1.xlsx"),
  "Study 1"
)
s2 <- read_study(
  here("data-raw", "joseph_apsr_2026", "milexp2.xlsx"),
  "Study 2",
  max(s1$respondent_id)
)

joseph <- bind_rows(s1, s2) |>
  mutate(outcome = factor(outcome))

usethis::use_data(joseph, overwrite = TRUE)
