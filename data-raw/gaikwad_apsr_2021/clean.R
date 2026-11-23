library(dplyr)
library(here)
library(tidyr)
library(usethis)

winsor_income <- function(x) pmin(x, quantile(x, 0.99, na.rm = TRUE)) / 1000

t1 <- readRDS(here(
  "data-raw", "gaikwad_apsr_2021", "data-t1-experiment-df.Rds"
)) |>
  mutate(income = winsor_income(b_income)) |>
  transmute(
    study = "Registration assistance",
    respondent_id = i_uniqueid,
    treatment = i_t1,
    cluster_id = NA_character_,
    block = NA_character_,
    weight = 1,
    female = b_female, age = b_age, muslim = b_muslim, scheduled_caste_tribe = b_sc_st,
    primary_education = b_primary_edu, income, married = b_married,
    residence_length = b_length_residence, owns_home = b_owns_home,
    has_city_voter_id = e_voter_id,
    voted_in_city = e_voted_2019,
    future_city_vote = e_vote_future,
    baseline_has_voter_id = b_has_village_voter_id,
    baseline_not_voted = b_not_voted_previously,
    baseline_future_vote = b_vote_mc_elecs_how_likely
  ) |>
  pivot_longer(
    c(has_city_voter_id, voted_in_city, future_city_vote),
    names_to = "outcome", values_to = "outcome_value"
  ) |>
  mutate(baseline_outcome = case_when(
    outcome == "has_city_voter_id" ~ baseline_has_voter_id,
    outcome == "voted_in_city" ~ baseline_not_voted,
    outcome == "future_city_vote" ~ baseline_future_vote
  )) |>
  select(-starts_with("baseline_", ignore.case = FALSE), baseline_outcome)

t2 <- readRDS(here(
  "data-raw", "gaikwad_apsr_2021", "data-t2-experiment-df.Rds"
)) |>
  filter(i_attrition == 0) |>
  mutate(income = winsor_income(b_income)) |>
  transmute(
    study = "Political outreach",
    respondent_id = i_uniqueid,
    treatment = i_t2_treat,
    cluster_id = as.character(i_t2_cluster),
    block = as.character(i_t2_block),
    weight = i_t2_weight,
    female = b_female, age = b_age, muslim = b_muslim, scheduled_caste_tribe = b_sc_st,
    primary_education = b_primary_edu, income, married = b_married,
    residence_length = b_length_residence, owns_home = b_owns_home,
    baseline_outcome = b_politician_visits,
    campaign_exposure = e_campaign_exposure,
    politician_visits = e_campaign1_exposure_visits,
    canvassed_at_home = e_campaign2_exposure_canvassed,
    campaign_gifts = e_campaign3_exposure_gifts,
    migrant_focused_campaigning = e_campaign4_exposure_migrants,
    campaign_intensity = e_campaign5_exposure_hardwork
  ) |>
  pivot_longer(
    c(campaign_exposure, politician_visits, canvassed_at_home, campaign_gifts,
      migrant_focused_campaigning, campaign_intensity),
    names_to = "outcome", values_to = "outcome_value"
  )

gaikwad <- bind_rows(t1, t2)

use_data(gaikwad, overwrite = TRUE)
