library(dplyr)
library(here)
library(usethis)

load(here("data-raw", "rivera_burgos_apsr_2023", "puertorico.RData"))

rivera_burgos <- puertorico |>
  transmute(
    respondent_id = row_number(),
    dark_skin = as.numeric(treat_race),
    spanish_language = as.numeric(treat_lang),
    federal_aid = as.numeric(federal_aid),
    statehood = as.numeric(statehood),
    puerto_rican_vote = as.numeric(puerto_rican_vote),
    trump_approval = as.numeric(approval_trump),
    age = as.numeric(age),
    female = as.numeric(female),
    education = as.numeric(edu),
    white = as.numeric(white),
    south = as.numeric(south),
    republican = as.numeric(republican),
    trump_support = as.numeric(trump),
    income = as.numeric(income),
    knows_puerto_rican_citizenship = as.numeric(citizenship_pr),
    believes_english_spoken_in_puerto_rico = as.numeric(language_pr_bin),
    republican_missing = as.numeric(republican_mis),
    trump_support_missing = as.numeric(trump_mis),
    income_missing = as.numeric(income_mis),
    citizenship_knowledge_missing = as.numeric(citizenship_pr_mis),
    language_knowledge_missing = as.numeric(language_pr_mis)
  )

use_data(rivera_burgos, overwrite = TRUE)
