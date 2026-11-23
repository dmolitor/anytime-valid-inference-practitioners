library(dplyr)
library(here)
library(tidyr)
library(usethis)

rescale01 <- function(x) {
  (x - min(x, na.rm = TRUE)) / (max(x, na.rm = TRUE) - min(x, na.rm = TRUE))
}

load(here("data-raw", "bakker_apsr_2021", "B5_experiment.Rdata"))

b5 <- merged |>
  # Figure 5 follows the preregistration and retains respondents who passed
  # both parts of the wave-1 attention check.
  filter(Q3.9_3 == "Taxes", Q3.9_5 == "None of the above") |>
  mutate(
    abortion = na_if(as.numeric(Q3.8), 6),
    gay_marriage = na_if(as.numeric(Q3.10), 6),
    immigrants = 6 - na_if(as.numeric(Q3.11), 6),
    college = na_if(as.numeric(Q3.12), 6),
    pid = case_when(
      Q3.2 == "Strong Republican" ~ 7,
      Q3.2 == "Not very strong Republican" ~ 6,
      Q3.3 == "Strong Democrat" ~ 1,
      Q3.3 == "Not very strong Democrat" ~ 2,
      Q3.4 == "Closer to the Democratic Party" ~ 3,
      Q3.4 == "Closer to the Republican Party" ~ 5,
      Q3.4 == "Neither" ~ 4
    ),
    approval = na_if(as.numeric(Q3.13), 6),
    ideology = na_if(as.numeric(Q3.5), 8),
    responsibility_1 = na_if(as.numeric(Q3.7), 6),
    responsibility_2 = na_if(as.numeric(Q3.6), 6),
    general = rowMeans(data.frame(
      rescale01(responsibility_2), rescale01(responsibility_1), rescale01(ideology),
      rescale01(pid), rescale01(6 - approval), rescale01(gay_marriage),
      rescale01(abortion), rescale01(immigrants), rescale01(college)
    ), na.rm = TRUE),
    symbolic = rowMeans(data.frame(rescale01(pid), rescale01(ideology), rescale01(6 - approval)), na.rm = TRUE),
    cultural = rowMeans(data.frame(rescale01(gay_marriage), rescale01(abortion), rescale01(immigrants), rescale01(college)), na.rm = TRUE),
    economic = rowMeans(data.frame(rescale01(responsibility_2), rescale01(responsibility_1)), na.rm = TRUE),
    openness = 1 - rescale01(rowMeans(data.frame(bfiartistic, bfiimagination, bfioriginal))),
    conscientiousness = rescale01(rowMeans(data.frame(bfic1, bfic2, bfic3))),
    pid = rescale01(pid), ideology = rescale01(ideology), approval = rescale01(6 - approval),
    gender = case_match(as.numeric(Q4.3), 1 ~ "Male", 2 ~ "Female", 3 ~ "Other"),
    age = as.numeric(Q4.6),
    education = case_when(as.numeric(Q4.7) <= 2 ~ "HS or Less", as.numeric(Q4.7) == 3 ~ "Some College", as.numeric(Q4.7) %in% 4:5 ~ "College+"),
    race = case_when(Q4.4 == "Yes" ~ "Hispanic", Q4.5 == "White" ~ "White", Q4.5 == "Black or African American" ~ "Black", TRUE ~ "Other"),
    study = "Big Five", participated_twice = 0,
    respondent_id = paste0("b5_", id)
  ) |>
  select(respondent_id, politics2nd, gender, age, race, education, study,
    participated_twice, openness, conscientiousness, ideology, pid, symbolic,
    general, approval, cultural, economic) |>
  pivot_longer(c(openness, conscientiousness), names_to = "personality_dimension", values_to = "closed_personality") |>
  pivot_longer(c(ideology, pid, symbolic, general, approval, cultural, economic), names_to = "attitude_dimension", values_to = "political_preference")

load(here("data-raw", "bakker_apsr_2021", "Auth_experiment_data.Rdata"))

auth <- both |>
  mutate(
    respondent_id = paste0("auth_", row_number()),
    symbolic = rowMeans(data.frame(ideology, pid7)),
    closed_personality = rescale01(authoritarianism),
    ideology = rescale01(ideology), pid = rescale01(pid7), symbolic = rescale01(symbolic),
    study = "Authoritarianism", participated_twice = as.numeric(id == 2),
    personality_dimension = "authoritarianism"
  ) |>
  select(respondent_id, politics2nd = politicscondition, gender, age, race, education,
    study, participated_twice, personality_dimension, closed_personality,
    ideology, pid, symbolic) |>
  pivot_longer(c(ideology, pid, symbolic), names_to = "attitude_dimension", values_to = "political_preference")

bakker <- bind_rows(b5, auth) |>
  transmute(
    respondent_id,
    politics_condition = as.numeric(politics2nd),
    gender = factor(gender), age, race = factor(race), education = factor(education),
    study = factor(study), participated_twice,
    personality_dimension = factor(personality_dimension),
    attitude_dimension = factor(attitude_dimension),
    closed_personality, political_preference
  ) |>
  filter(!is.na(closed_personality), !is.na(political_preference), !is.na(politics_condition))

use_data(bakker, overwrite = TRUE)
