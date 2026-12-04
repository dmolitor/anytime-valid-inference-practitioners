library(dplyr)
library(here)
library(readr)
library(usethis)

uk <- read_tsv(
  here("data-raw", "turnbull_dugarte_apsr_2024", "study1_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = responseid,
    country = "United Kingdom",
    treatment = as.numeric(treatment),
    support = as.numeric(support),
    pro_immigrant = as.numeric(immbelow == 0),
    weight = 1
  )

load(here("data-raw", "turnbull_dugarte_apsr_2024", "study2_data.Rda"))

spain <- spain |>
  transmute(
    respondent_id = ResponseId,
    country = "Spain",
    treatment = as.numeric(treat),
    support = as.numeric(support),
    pro_immigrant = as.numeric(immdum == 1),
    weight = as.numeric(nationalweight)
  )

turnbull_dugarte <- bind_rows(uk, spain)

use_data(turnbull_dugarte, overwrite = TRUE)
