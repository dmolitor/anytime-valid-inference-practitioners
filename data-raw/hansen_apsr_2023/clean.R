library(dplyr)
library(here)
library(readr)
library(usethis)

hansen <- read_tsv(
  here("data-raw", "hansen_apsr_2023", "Data3.tab"),
  show_col_types = FALSE
) |>
  mutate(stimulus = parse_number(experimentalconditions_do)) |>
  transmute(
    respondent_id = row_number(),
    effort = as.numeric(stimulus %% 2 == 1),
    prosocial = as.numeric(stimulus %in% c(1, 2, 5, 6)),
    support_welfare = (deppoor_1 - 1) / 6,
    poor_inequality = (deppoor_2 - 1) / 6,
    help_poor = (deppoor_3 - 1) / 6,
    demand_from_rich = ((8 - deprich_1) - 1) / 6,
    oppose_taxing_rich = ((8 - deprich_2) - 1) / 6,
    rich_inequality = ((8 - deprich_3) - 1) / 6
  )

use_data(hansen, overwrite = TRUE)
