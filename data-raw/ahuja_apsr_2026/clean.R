library(dplyr)
library(here)
library(readr)

ahuja <- read_tsv(
  here("data-raw", "ahuja_apsr_2026", "merged_final_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    treatment = as.integer(treatment_status),
    married = as.integer(married),
    children = respondent_children_num,
    knows_mp_system = as.integer(ballot_knowledge_mp == "Preferred party"),
    knows_president_system = as.integer(
      ballot_knowledge_president == "Preferred candidate"
    ),
    knows_women_rule = as.integer(
      knowledge_women_system == "Agree with Statement 1"
    )
  )

usethis::use_data(ahuja, overwrite = TRUE)
