library(dplyr)
library(here)
library(readr)
library(usethis)

medicare <- read_tsv(
  here("data-raw", "haselswerdt_apsr_2020", "medreform.tab"),
  show_col_types = FALSE
) |>
  filter(range == 1) |>
  transmute(
    study = "Medicare reform",
    respondent_id = row_number(),
    carveout = as.numeric(carveout),
    affected_cohort = as.numeric(beforecut),
    policy_approval = approval
  )

student_debt <- read_tsv(
  here("data-raw", "haselswerdt_apsr_2020", "studdebt.tab"),
  show_col_types = FALSE
) |>
  transmute(
    study = "Student debt relief",
    respondent_id = row_number(),
    carveout = as.numeric(carveout),
    affected_cohort = as.numeric(beforecut),
    policy_approval = approve
  )

haselswerdt <- bind_rows(medicare, student_debt)

use_data(haselswerdt, overwrite = TRUE)
