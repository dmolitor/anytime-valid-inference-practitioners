library(dplyr)
library(here)
library(readr)
library(usethis)

collins <- read_tsv(
  here("data-raw", "collins_apsr_2021", "DMSM_data_all_responses.tab"),
  show_col_types = FALSE
) |>
  filter(Duration > 60, !is.na(Q15), !is.na(Q18), Q15 != "", Q18 != "") |>
  transmute(
    respondent_id = row_number(),
    treatment = factor(case_when(
      Group == "Block2" ~ "Standard",
      Group == "Block3" ~ "Participation",
      Group == "Block4" ~ "Deliberation"
    ), levels = c("Standard", "Participation", "Deliberation")),
    trust_pre = case_match(Q13,
      "None at all" ~ 0, "A little" ~ 0.25, "A moderate amount" ~ 0.5,
      "A lot" ~ 0.75, "A great deal" ~ 1
    ),
    trust_post = case_match(Q17,
      "None at all" ~ 0, "A little" ~ 0.25, "A moderate amount" ~ 0.5,
      "A lot" ~ 0.75, "A great deal" ~ 1
    ),
    willingness_to_attend = case_match(Q18,
      "very unwilling" ~ 0, "somewhat unwilling" ~ 0.17, "unwilling" ~ 0.34,
      "neither willing nor unwilling" ~ 0.51, "somewhat willing" ~ 0.68,
      "willing" ~ 0.85, "extremely willing" ~ 1
    ),
    board_dialogue = case_match(Q10,
      "Very bad" ~ 0, "Bad" ~ 0.17, "Somewhat bad" ~ 0.34,
      "Not sure" ~ 0.51, "Somewhat good" ~ 0.68, "Good" ~ 0.85,
      "Very good" ~ 1
    ),
    prior_attendance = case_match(Q12,
      "I have never attended a school board meeting" ~ 0,
      "Over 10 years ago" ~ 0.25, "Between 6-10 years" ~ 0.5,
      "Between 2-5 years ago" ~ 0.75, "Within the last year" ~ 1
    ),
    board_involvement = case_match(Q11,
      "Very bad" ~ 0, "Bad" ~ 0.17, "Somewhat bad" ~ 0.34,
      "Not sure" ~ 0.51, "Somewhat good" ~ 0.68, "Good" ~ 0.85,
      "Very good" ~ 1
    ),
    school_satisfaction = case_match(Q9,
      "Extremely dissatisfied" ~ 0, "Somewhat dissatisfied" ~ 0.17,
      "Neither satisfied nor dissatisfied" ~ 0.51, "Slightly satisfied" ~ 0.68,
      "Somewhat satisfied" ~ 0.85, "Extremely satisfied" ~ 1
    ),
    not_active_in_schools = as.numeric(Q4 == "Non-parent who is not active in the schools"),
    teacher_pay_issue = as.numeric(Q1 == "Teacher salaries are too low"),
    school_funding_issue = as.numeric(Q1 == "Not enough school funding"),
    white = as.numeric(S2 == "White"),
    low_income = as.numeric(S4 %in% c("Less than $25,000", "$25,000 - $49,999")),
    female = as.numeric(S3 == "Female")
  ) |>
  filter(!is.na(treatment))

use_data(collins, overwrite = TRUE)
