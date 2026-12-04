library(dplyr)
library(here)
library(tidyr)
library(usethis)

load(here("data-raw", "peterson_apsr_2021", "experiment1.RData"))
load(here("data-raw", "peterson_apsr_2021", "experiment2.RData"))
load(here("data-raw", "peterson_apsr_2021", "experiment3.RData"))

experiment1_clean <- experiment1 |>
  # The official Table 2 code uses the same complete-case sample for all three
  # outcomes, requiring both media thermometers before fitting any model.
  filter(!is.na(ownmedia.therm), !is.na(outmedia.therm)) |>
  transmute(
    experiment = "Experiment 1",
    respondent_id = ResponseId,
    condition = factor(outparty.full.partisan, levels = c(
      "no exposure", "outparty-exposure-neutral", "outparty-exposure-partisan",
      "ownparty-exposure-neutral", "ownparty-exposure-partisan"
    )),
    partisan = factor(pid_main),
    prior_bias = NA_real_,
    in_party_media = ownmedia.therm,
    out_party_media = outmedia.therm,
    media_difference = media.polarization
  ) |>
  pivot_longer(
    c(in_party_media, out_party_media, media_difference),
    names_to = "outcome", values_to = "outcome_value"
  )

experiment2_clean <- experiment2 |>
  transmute(
    experiment = "Experiment 2",
    respondent_id = ResponseId,
    condition = factor(outparty, levels = c("control", "hostile", "neutral", "nonpolitical")),
    partisan = factor(democrat.treatment),
    prior_bias = outparty.outlet.bias,
    out_party_media = outparty.outlet,
    media_difference = media.polarization
  ) |>
  pivot_longer(
    c(out_party_media, media_difference),
    names_to = "outcome", values_to = "outcome_value"
  )

experiment3_clean <- experiment3 |>
  transmute(
    experiment = "Experiment 3",
    respondent_id = ResponseId,
    condition = factor(outparty, levels = c("hostile", "neutral")),
    partisan = factor(democrat),
    prior_bias = outparty.outlet.bias,
    out_party_media = outparty.outlet,
    media_difference = media.polarization,
    out_party_component = outparty_prcomp
  ) |>
  pivot_longer(
    c(out_party_media, media_difference, out_party_component),
    names_to = "outcome", values_to = "outcome_value"
  )

peterson <- bind_rows(experiment1_clean, experiment2_clean, experiment3_clean) |>
  filter(!is.na(condition), !is.na(outcome_value))

use_data(peterson, overwrite = TRUE)
