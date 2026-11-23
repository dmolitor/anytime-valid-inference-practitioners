library(dplyr)
library(here)
library(readr)
library(usethis)

nicholson <- read_tsv(
  here("data-raw", "nicholson_apsr_2023", "listexp_rep_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = factor(respondent),
    central_trust_count = as.numeric(trustlist),
    central_trust_treatment = as.numeric(treat_centraltrust),
    local_trust_count = as.numeric(trustlist),
    local_trust_treatment = as.numeric(treat_localtrust),
    term_limit_count = as.numeric(termlist),
    term_limit_treatment = as.numeric(treat_term),
    neutral_term_limit = as.numeric(termlimit_a == 3),
    weight = as.numeric(weight_internet)
  )

use_data(nicholson, overwrite = TRUE)
