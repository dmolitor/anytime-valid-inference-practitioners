library(dplyr)
library(here)
library(readr)
library(usethis)

mazumder <- read_csv(here("data-raw", "mazumder_apsr_2024", "mazumder_minimal.csv"), show_col_types = FALSE) |>
  mutate(
    respondent_id = as.character(rid),
    across(starts_with("cje_"), factor),
    cje_corporate_gov = relevel(
      cje_corporate_gov,
      ref = "Privately owned by non-worker shareholders"
    )
  ) |>
  select(-rid)

use_data(mazumder, overwrite = TRUE)
