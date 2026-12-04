library(dplyr)
library(here)
library(tibble)
library(usethis)

load(here("data-raw", "smith_apsr_2024", "RGC_Contribution_Experiment_Data.rdata"))

contribution <- bind_rows(
  df |>
    filter(suppb >= 0) |>
    transmute(
      experiment = "Contribution",
      organization = "Black organization",
      racial_group_consciousness = as.numeric(rgcmean),
      platform = as.numeric(mturk),
      support = as.numeric(suppb),
      behavioral_outcome = as.numeric(contb)
    ),
  df |>
    filter(suppw >= 0) |>
    transmute(
      experiment = "Contribution",
      organization = "Race-neutral organization",
      racial_group_consciousness = as.numeric(rgcmean),
      platform = as.numeric(mturk),
      support = as.numeric(suppw),
      behavioral_outcome = as.numeric(contw)
    )
)

load(here("data-raw", "smith_apsr_2024", "RGC_Time_Experiment_Data.RData"))

time <- bind_rows(
  timedv_final |>
    filter(blacksupport >= 0) |>
    transmute(
      experiment = "Time",
      organization = "Black organization",
      racial_group_consciousness = as.numeric(rgcmean),
      platform = NA_real_,
      support = as.numeric(blacksupport),
      behavioral_outcome = as.numeric(QuestionsBlack)
    ),
  timedv_final |>
    filter(whitesupport >= 0) |>
    transmute(
      experiment = "Time",
      organization = "Race-neutral organization",
      racial_group_consciousness = as.numeric(rgcmean),
      platform = NA_real_,
      support = as.numeric(whitesupport),
      behavioral_outcome = as.numeric(QuestionsWhite)
    )
)

smith <- bind_rows(contribution, time) |>
  mutate(
    experiment = factor(experiment),
    organization = factor(organization)
  )

use_data(smith, overwrite = TRUE)
