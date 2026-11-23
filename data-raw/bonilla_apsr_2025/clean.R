library(dplyr)
library(here)
library(readr)

bonilla <- read_tsv(
  here("data-raw", "bonilla_apsr_2025", "study1_raw.tab"),
  show_col_types = FALSE
) |>
  mutate(
    party_id = case_when(
      partyid == 1 & partyid_a == 1 ~ 1L,
      partyid == 1 & partyid_a == 2 ~ 2L,
      partyid_c == 1 ~ 3L,
      partyid_c == 3 ~ 4L,
      partyid_c == 2 ~ 5L,
      partyid == 2 & partyid_a == 2 ~ 6L,
      partyid == 2 & partyid_a == 1 ~ 7L
    ),
    republican = case_when(
      party_id > 4 ~ 1,
      party_id < 4 ~ 0
    ),
    copartisan = case_when(
      republican == 1 & Party == 1 ~ 1,
      republican == 0 & Party == 0 ~ 1,
      republican == 1 & Party == 0 ~ 0,
      republican == 0 & Party == 1 ~ 0
    )
  ) |>
  filter(!is.na(copartisan)) |>
  transmute(
    respondent_id = ResponseId,
    promise = factor(
      Retro,
      levels = c(0, 1, 2),
      labels = c("Broken", "Partial", "Kept")
    ),
    copartisan = factor(
      copartisan,
      levels = c(0, 1),
      labels = c("Out-party", "In-party")
    ),
    approval = ((4 - B_fav) / 3 + (5 - B_vote) / 4) / 2,
    accountability = ((4 - B_act) / 3 + (4 - B_suc) / 3) / 2
  )

usethis::use_data(bonilla, overwrite = TRUE)
