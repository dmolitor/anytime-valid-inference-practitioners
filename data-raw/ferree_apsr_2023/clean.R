library(dplyr)
library(here)
library(readr)
library(usethis)

ferree <- read_tsv(
  here("data-raw", "ferree_apsr_2023", "FinalDataSet.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = factor(SbjNumNew),
    documents = as.numeric(documents),
    permission = as.numeric(permissionfrom),
    local_demographics = as.numeric(localdemographics),
    help = as.numeric(help),
    married = as.numeric(maritalstatus),
    male_owner = as.numeric(gender),
    attempt_land_take = as.numeric(trytakeland),
    successful_land_take = as.numeric(succeedtakeland),
    recommend_land_take = as.numeric(recommend)
  ) |>
  filter(!is.na(respondent_id))

use_data(ferree, overwrite = TRUE)
