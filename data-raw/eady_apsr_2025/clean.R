library(dplyr)
library(here)

eady <- readRDS(here("data-raw", "eady_apsr_2025", "Paired_Conjoint_Data.rds")) |>
  filter(!is.na(chose_profile)) |>
  transmute(
    respondent_id = paste(respondent_type, id, sep = "-"),
    respondent_type = factor(respondent_type, levels = c("Politician", "Citizen")),
    toxicity_choice = chose_profile,
    politician_text = factor(text_pol),
    user_reply = factor(text_user),
    copartisan = factor(party_pol_copartisan),
    politician_gender = factor(woman_pol),
    user_gender = factor(woman_user),
    gendered_text = factor(gendered)
  )

usethis::use_data(eady, overwrite = TRUE)
