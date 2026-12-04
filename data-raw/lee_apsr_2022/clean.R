library(dplyr)
library(here)
library(readr)
library(usethis)

lee_2022 <- read_tsv(
  here("data-raw", "lee_apsr_2022", "public_access_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    issue = recode(
      issue,
      NEP = "Needle exchange",
      GMO = "GMO ban",
      RC = "Rent control"
    ),
    treated = as.numeric(treated),
    expert_accuracy = as.numeric(accuracy),
    policy_congruence = as.numeric(preference)
  )

use_data(lee_2022, overwrite = TRUE)
