library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

twitter <- read_tsv(
  here("data-raw", "siegel_apsr_2020", "twitter_data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    experiment = "Twitter",
    respondent_id = as.character(subject_id),
    treatment = factor(
      treatment_num,
      levels = 0:5,
      labels = c(
        "Control", "Arab identity", "Religious identity",
        "Arab identity (elite)", "Religious identity (elite)", "No identity"
      )
    ),
    day = tpd_anti_shia_post - tpd_anti_shia_pre,
    week = week_anti_shia_post - week_anti_shia_pre,
    two_weeks = two_weeks_anti_shia_post - two_weeks_anti_shia_pre,
    month = month_anti_shia_post - month_anti_shia_pre
  ) |>
  pivot_longer(
    c(day, week, two_weeks, month),
    names_to = "outcome",
    values_to = "outcome_value"
  )

survey <- read_tsv(
  here("data-raw", "siegel_apsr_2020", "survey_data.tab"),
  show_col_types = FALSE
)

combined_rating <- function(suffix) {
  sectarian <- rowMeans(survey[paste0(c("Tweet1_", "Tweet2_", "Tweet3_", "Tweet5_"), suffix)])
  counter_sectarian <- rowMeans(survey[paste0(c("Tweet8_", "Tweet6_", "Tweet4_", "Tweet7_"), suffix)])
  sectarian - counter_sectarian
}

survey <- survey |>
  transmute(
    experiment = "Survey",
    respondent_id = as.character(Id),
    treatment = factor(
      Prmt,
      levels = 1:5,
      labels = c(
        "Control", "Religious identity", "National identity",
        "Religious identity (elite)", "National identity (elite)"
      )
    ),
    tweet_rating = combined_rating(1),
    user_rating = combined_rating(2),
    share_likelihood = combined_rating(3)
  ) |>
  pivot_longer(
    c(tweet_rating, user_rating, share_likelihood),
    names_to = "outcome",
    values_to = "outcome_value"
  )

siegel <- bind_rows(twitter, survey)

use_data(siegel, overwrite = TRUE)
