library(dplyr)
library(here)
library(readr)
library(usethis)

quek <- read_tsv(
  here("data-raw", "quek_apsr_2021", "signalmech.tab"),
  show_col_types = FALSE
) |>
  filter(waiver != 2, yob >= 2, citizen == 1, end == 1) |>
  transmute(
    respondent_id = row_number(),
    mechanism = factor(mech, levels = 1:4, labels = c(
      "Sunk costs", "Tied hands", "Installment costs", "Reducible costs"
    )),
    cost = factor(cost, levels = c(0, 2, 10), labels = c("Costless", "Low cost", "High cost")),
    credibility = case_when(
      fulfil == 1 ~ fulfil1,
      fulfil == 2 ~ fulfil2,
      fulfil == 3 ~ fulfil3
    ) - 1
  ) |>
  filter(!is.na(mechanism), !is.na(cost), !is.na(credibility))

use_data(quek, overwrite = TRUE)
