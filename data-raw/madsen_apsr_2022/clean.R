library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

madsen <- read_tsv(
  here("data-raw", "madsen_apsr_2022", "final_data.tab"),
  show_col_types = FALSE
) |>
  mutate(
    respondent_id = ResponseId,
    age_group = case_when(
      QQuotas2 >= 18 & QQuotas2 <= 34 ~ "18-34",
      QQuotas2 >= 35 & QQuotas2 <= 50 ~ "35-50",
      QQuotas2 >= 51 ~ "51+"
    ),
    college = if_else(
      QQuotas3 %in% c(
        "ISCED 5: Short-cycle tertiary education",
        "ISCED 6: Bachelor’s or equivalent level",
        "ISCED 7: Master’s or equivalent level",
        "ISCED 8: Doctoral or equivalent level"
      ),
      "College",
      "Non-College"
    ),
    stratum = factor(paste(country, QQuotas1, college, age_group, sep = "|")),
    vignette = case_when(
      vignette == "immigration" ~ "Deportation",
      vignette == "other" & country %in% c("uk", "denmark") ~ "Quran burning",
      vignette == "other" & country %in% c("spain", "france") ~ "Eviction",
      TRUE ~ "Pride Parade"
    ),
    disagreement = as.numeric(judgment == "disagree"),
    no_court = as.numeric(judgment == "nocourt"),
    case_outcome = case_when(
      outcome == "can" & judgment == "agree" ~ 0,
      outcome == "can" & judgment == "disagree" ~ 1,
      outcome == "cannot" & judgment == "disagree" ~ 0,
      outcome == "cannot" & judgment == "agree" ~ 1,
      outcome == "can" & judgment == "nocourt" ~ 0,
      outcome == "cannot" & judgment == "nocourt" ~ 1
    )
  ) |>
  transmute(
    respondent_id,
    stratum,
    vignette,
    disagreement,
    no_court,
    case_outcome,
    agree_with_decision = if_else(is.na(D1), NA_real_, as.numeric(!grepl("disagree", D1, ignore.case = TRUE))),
    implement_decision = if_else(is.na(D2), NA_real_, as.numeric(!grepl("disagree", D2, ignore.case = TRUE))),
    accept_court_authority = if_else(is.na(D3), NA_real_, as.numeric(!grepl("disagree", D3, ignore.case = TRUE)))
  ) |>
  pivot_longer(
    cols = c(agree_with_decision, implement_decision, accept_court_authority),
    names_to = "outcome",
    values_to = "response"
  ) |>
  filter(vignette != "Pride Parade")

use_data(madsen, overwrite = TRUE)
