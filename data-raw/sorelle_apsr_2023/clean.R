library(dplyr)
library(here)
library(readr)

sorelle <- read_tsv(
  here("data-raw", "sorelle_apsr_2023", "3-experiment1.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    narrow_treatment = case_when(
      t1_name == 1 ~ 1,
      control == 1 ~ 0,
      TRUE ~ NA_real_
    ),
    expansive_treatment = case_when(
      t2_complain == 1 ~ 1,
      control == 1 ~ 0,
      TRUE ~ NA_real_
    ),
    contact_cfpb = as.numeric(cfpb),
    contact_lender = as.numeric(bank)
  )

sorelle2 <- read_tsv(
  here("data-raw", "sorelle_apsr_2023", "5-experiment2.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    expansive_visualization = as.numeric(t1_viz),
    blame_gap = (blame_bank + blame_con) / 2 -
      (blame_congress + blame_fed + blame_pres) / 3
  )

usethis::use_data(
  sorelle,
  sorelle2,
  overwrite = TRUE
)
