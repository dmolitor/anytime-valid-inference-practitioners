library(dplyr)
library(here)

alarian <- readRDS(
  here("data-raw", "alarian_apsr_2025", "data_pooled.rds")
) |>
  filter(study != "Pooled") |>
  transmute(
    respondent_id = row_number(),
    study = factor(study),
    treatment = factor(
      treatment,
      levels = c(1, 2, 3),
      labels = c("Control", "Copartisan", "Counterpartisan")
    ),
    own_local_elections = vote_ownc,
    us_local_elections = vote_usc,
    ballot_access = ballotc,
    requested_information = more_infoc
  )

usethis::use_data(alarian, overwrite = TRUE)
