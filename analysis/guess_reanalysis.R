suppressPackageStartupMessages({
  library(avlm)
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(ggplot2)
  library(here)
  library(purrr)

  suppressMessages({ devtools::load_all() })
})

set.seed(513062)

# This script replicates the primary ITT point estimates from Guess et al.
# but does so in an anytime-valid manner. We also include a null-hypothesis
# test by randomly permuting the assigned treatment and ensure our estimates
# cover the true null effect of 0.
#
# We estimate the effect of {Media literacy intervention} on
# {respondents' trust in False news} in Table 1 (USA) and
# Table 2 (India, Online sample). To be crystal, cathedral clear, we replicate
# estimates from (Table 1, Column 1, Row 1) and (Table 2, Column 1, Row 1).


# -----------------------------------------------------------------------------
# This section literally just replicates the paper's reported
# estimates from Tables 1 & 2
# -----------------------------------------------------------------------------

estimate_itt <- function(data) {
  respondent_data <- data |>
    summarize(
      false_accuracy = mean(perceived_accuracy[news_type == "false"]),
      mainstream_accuracy = mean(perceived_accuracy[news_type == "mainstream"]),
      .by = c(respondent_id, treatment)
    ) |>
    mutate(discernment = mainstream_accuracy - false_accuracy)

  list(
    false_accuracy = feols(
      perceived_accuracy ~ treatment | headline_id,
      data = filter(data, news_type == "false"),
      cluster = ~respondent_id
    ),
    mainstream_accuracy = feols(
      perceived_accuracy ~ treatment | headline_id,
      data = filter(data, news_type == "mainstream"),
      cluster = ~respondent_id
    ),
    discernment = feols(
      discernment ~ treatment,
      data = respondent_data,
      vcov = "hetero"
    )
  )
}

tidy_itt <- function(models, sample) {
  imap_dfr(
    models,
    ~ tidy(.x, conf.int = TRUE) |>
      filter(term == "treatment") |>
      transmute(
        sample,
        outcome = .y,
        estimate,
        std_error = std.error,
        conf_low = conf.low,
        conf_high = conf.high,
        p_value = p.value,
        n = nobs(.x)
      )
  )
}

us_models <- estimate_itt(guess_us)
india_models <- suppressMessages({ estimate_itt(guess_india) })

# Compare these results to Tables 1 and 2 (main ITT estimates)
itt_results <- bind_rows(
  tidy_itt(us_models, "USA"),
  tidy_itt(india_models, "India")
)


# -------------------------------------------------------------------------------
# This section re-analyzes the main ITT estimates for the US (wave 1) and
# India online (wave 1) samples. It does so in an anytime-valid manner,
# generating estimates every 50 new survey respondents (ordered by responde time)
# -------------------------------------------------------------------------------

all_data <- bind_rows(
  mutate(filter(guess_us, news_type == "false"), country = "USA"),
  mutate(filter(guess_india, news_type == "false"), country = "India")
)

# Tables 1 and 2 use two-sided tests with a 5% significance level.
guess_alpha <- 0.05

# Reanalyze anytime-valid
av_df <- av_reanalyze(
  formula = perceived_accuracy ~ treatment + factor(headline_id),
  data = all_data,
  group = "country",
  cluster = "respondent_id",
  alpha = guess_alpha,
  alternative = "two.sided",
  eval_n = 50
)

# Plot it!
guess_itt_plot <- plot(
  x = av_df,
  y = itt_results |>
    # The true estimate column MUST be named `truth`
    rename(country = sample, truth = estimate) |>
    filter(outcome == "false_accuracy") |>
    select(country, truth),
  by = "country"
)
guess_itt_plot <- guess_itt_plot +
  coord_cartesian(ylim = c(-0.5, 0.25)) +
  scale_fill_manual(values = c("USA" = "#698C7D", "India" = "#A44C3D")) +
  scale_color_manual(values = c("USA" = "#698C7D", "India" = "#A44C3D")) +
  theme(panel.grid.minor = element_blank())

ggsave(
  here::here("figures", "guess_reanalysis.png"),
  plot = guess_itt_plot,
  width = 4,
  height = 5,
  dpi = 500
)


# -------------------------------------------------------------------------------
# This section performs a null test of the main ITT estimates for the US (wave 1)
# and India online (wave 1) samples. It does so by randomly permuting treatment
# assignment to ensure that the true ITT of 0 holds in both samples. We analyze
# the data in the same manner as above and determine that our confidence sets
# always cover the true ITT of 0.
# -------------------------------------------------------------------------------

permuted_assignment <- all_data |>
  distinct(country, respondent_id, .keep_all = TRUE) |>
  select(country, respondent_id, treatment) |>
  group_by(country) |>
  mutate(treatment_permuted = shuffle(treatment), treatment = NULL) |>
  ungroup()

all_data_permuted <- all_data |>
  left_join(
    permuted_assignment,
    by = c("country", "respondent_id"),
    relationship = "many-to-one",
    unmatched = "error"
  ) |>
  mutate(treatment = treatment_permuted, treatment_permuted = NULL)

# Reanalyze anytime-valid with permuted data
av_df_permuted <- av_reanalyze(
  formula = perceived_accuracy ~ treatment + factor(headline_id),
  data = all_data_permuted,
  group = "country",
  cluster = "respondent_id",
  alpha = guess_alpha,
  alternative = "two.sided",
  eval_n = 50
)

# Plot it!
guess_itt_permuted_plot <- plot(
  x = av_df_permuted,
  y = tribble(
    ~country , ~truth,
    "USA", 0,
    "India", 0
  ),
  by = "country"
)
guess_itt_permuted_plot <- guess_itt_permuted_plot +
  coord_cartesian(ylim = c(-0.25, 0.25)) +
  scale_fill_manual(values = c("USA" = "#698C7D", "India" = "#A44C3D")) +
  scale_color_manual(values = c("USA" = "#698C7D", "India" = "#A44C3D")) +
  theme(panel.grid.minor = element_blank())

suppressWarnings({
  ggsave(
    here::here("figures", "guess_reanalysis_permuted.png"),
    plot = guess_itt_permuted_plot,
    width = 4,
    height = 5,
    dpi = 500
  )
})


# -------------------------------------------------------------------------------
# Save one standardized row per reanalyzed finding
# -------------------------------------------------------------------------------

guess_fixed_findings <- itt_results |>
  filter(outcome == "false_accuracy") |>
  transmute(
    country = sample,
    fixed_estimate = estimate,
    fixed_rejected = p_value < guess_alpha
  )

guess_findings <- av_df |>
  group_by(country) |>
  summarize(
    av_final_estimate = estimate[which.max(n)],
    av_rejected = any(stat_sig),
    first_rejection_n = if (any(stat_sig)) min(n[stat_sig]) else NA_integer_,
    full_n = max(n),
    .groups = "drop"
  ) |>
  left_join(
    guess_fixed_findings,
    by = "country",
    relationship = "one-to-one"
  ) |>
  transmute(
    study = "Guess et al. (2020)",
    finding = paste0(
      country,
      ": Media literacy intervention on false-news perceived accuracy"
    ),
    fixed_estimate,
    fixed_rejected,
    av_final_estimate,
    av_rejected,
    first_rejection_n,
    full_n
  )

dir.create(here::here("tables"), showWarnings = FALSE)
utils::write.csv(
  guess_findings,
  here::here("tables", "guess_findings.csv"),
  row.names = FALSE,
  na = ""
)
