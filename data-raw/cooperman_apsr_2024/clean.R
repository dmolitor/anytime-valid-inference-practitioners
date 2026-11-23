library(dplyr)
library(here)
library(usethis)

load(here("data-raw", "cooperman_apsr_2024", "endline_hh.Rdata"))

cooperman <- hh_2019 |>
  transmute(
    respondent_id = factor(unique.id),
    bloc_voting = as.numeric(DV_bloc),
    participation = Participation,
    responsiveness = Responsiveness,
    endorsement = Endorsement,
    competition = Competition,
    constant_leadership = Constant
  )

use_data(cooperman, overwrite = TRUE)
