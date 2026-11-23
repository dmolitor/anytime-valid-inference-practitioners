library(dplyr)
library(here)
library(readr)
library(usethis)

perez_2023 <- read_tsv(
  here("data-raw", "perez_apsr_2023", "AntiBlacknessDynataData.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    treatment_downward = as.numeric(m1_condition == 2),
    treatment_downward_black = as.numeric(m1_condition == 3),
    liberal = (as.numeric(Q13) - 1) / 6,
    racial_resentment = (
      rowMeans(cbind(Q28, Q29, 8 - Q30, 8 - Q31), na.rm = FALSE) - 1
    ) / 6,
    black_policy_support = (
      rowMeans(cbind(Q33, Q34, Q35, Q36, Q37), na.rm = FALSE) - 1
    ) / 6
  )

use_data(perez_2023, overwrite = TRUE)
