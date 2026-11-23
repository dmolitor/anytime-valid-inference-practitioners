library(dplyr)
library(here)
library(readr)

peisakhin <- read_tsv(
  here("data-raw", "peisakhin_apsr_2025", "03_Dataset_replication.tab"),
  show_col_types = FALSE
) |>
  transmute(
    village = factor(IDV),
    enumerator = factor(enumerator),
    accepted_list = list_accept,
    hosted_displaced = visit5or6_hosting_dk,
    empathy_appeal = T_empathy,
    authority_appeal = T_authority,
    morality_appeal = T_morality,
    other_ethnicity,
    empathy_other_ethnicity = T_empathy_OTHER,
    authority_other_ethnicity = T_authority_OTHER,
    morality_other_ethnicity = T_morality_OTHER
  )

usethis::use_data(peisakhin, overwrite = TRUE)
