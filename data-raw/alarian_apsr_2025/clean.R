library(dplyr)
library(here)

alarian <- readRDS(
  here("data-raw", "alarian_apsr_2025", "data_pooled.rds")
) |>
  transmute(
    respondent_id = row_number(),
    study = factor(
      study,
      levels = c("Pooled", "Florida Study", "U.S. Study")
    ),
    treatment = factor(
      treatment,
      levels = c(1, 2, 3),
      labels = c("Control", "Copartisan", "Counterpartisan")
    ),
    own_local_elections = vote_ownc,
    us_local_elections = vote_usc,
    ballot_access = ballotc,
    requested_information = more_infoc,
    complete_covariates = if_else(
      study == "Florida Study",
      complete.cases(
        college, male, white, latino, republican, independent,
        strong_partisan, work, w_partner, att_mig, native_born,
        interest_politics
      ),
      complete.cases(
        college, male, white, latino, republican, strong_partisan,
        work, w_partner, att_mig, native_born, interest_politics
      )
    )
  )

usethis::use_data(alarian, overwrite = TRUE)
