suppressPackageStartupMessages({
  library(avlm)
  library(broom)
  library(dplyr)
  library(fixest)
  library(ggplot2)
  library(here)
  library(purrr)

  source(here::here("R", "utils.R"))
})

load(here("data", "guess_us.rda"))
load(here("data", "guess_india.rda"))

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

# Reanalyze anytime-valid
av_df <- av_reanalyze(
  formula = perceived_accuracy ~ treatment + factor(headline_id),
  data = all_data,
  group = "country",
  cluster = "respondent_id",
  eval_n = 50
)

# Calculate the sample size when the effect is detected stat. sig.
av_df_plot <- av_df |>
  group_by(country) |>
  mutate(
    stat_sig_remaining = rev(
      cumall(rev(coalesce(stat_sig, FALSE)))
    ),
    first_stat_sig = ifelse(
      any(stat_sig_remaining),
      min(n[stat_sig_remaining]),
      NA
    )
  ) |>
  ungroup() |>
  select(-stat_sig_remaining) |>
  left_join(
    itt_results |>
      filter(outcome == "false_accuracy") |>
      select(sample, estimate) |>
      rename(true_itt = estimate),
    by = join_by(country == sample)
  )

# Plot it!
guess_itt_plot <- (
  ggplot(
    av_df_plot,
    aes(
      x = n,
      y = estimate,
      ymin = conf.low,
      ymax = conf.high,
      color = country,
      fill = country
    )
  ) +
  geom_line(linewidth = 0.5) +
  geom_ribbon(alpha = 0.3, color = NA) +
  geom_vline(
    aes(xintercept = first_stat_sig),
    linetype = "dashed",
    inherit.aes = TRUE
  ) +
  geom_hline(
    aes(yintercept = true_itt),
    linetype = "dotted",
    inherit.aes = TRUE
  ) +
  geom_text(
    aes(
      x = first_stat_sig,
      y = 0.2,
      label = paste0("Detected at N = ", first_stat_sig)
    ),
    hjust = -0.1,
    size = 3,
    na.rm = TRUE
  ) +
  # geom_errorbar(
  #   aes(x = final_n, y = estimate, ymin = conf_low, ymax = conf_high, color = sample),
  #   data = itt_results |>
  #     filter(outcome == "false_accuracy") |>
  #     mutate(final_n = c(4907, 3177)),
  #   inherit.aes = TRUE
  # ) +
  facet_wrap(~ country, nrow = 2, scales = "free_x") +
  coord_cartesian(ylim = c(-0.5, 0.25)) +
  labs(
    x = "Sample size (number of respondents)",
    y = "Estimated intent-to-treat effect"
  ) +
  scale_fill_manual(
    values = c("USA" = "#698C7D", "India" = "#A44C3D")
  ) +
  scale_color_manual(
    values = c("USA" = "#698C7D", "India" = "#A44C3D")
  ) +
  guides(fill = "none", color = "none") +
  theme_minimal() +
  theme(
    panel.grid.minor = element_blank()
  )
)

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

shuffle <- function(x) x[sample(1:length(x), length(x), replace = FALSE)]

permuted_assignment <- all_data |>
  distinct(respondent_id, .keep_all = TRUE) |>
  select(country, respondent_id, treatment) |>
  mutate(treatment_permuted = shuffle(treatment), treatment = NULL)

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
  eval_n = 50
)

# Plot av sequence and first time stat. sig. (if ever)
av_df_permuted_plot <- av_df_permuted |>
  group_by(country) |>
  mutate(
    stat_sig_remaining = rev(
      cumall(rev(coalesce(stat_sig, FALSE)))
    ),
    first_stat_sig = ifelse(
      any(stat_sig_remaining),
      min(n[stat_sig_remaining]),
      NA
    )
  ) |>
  ungroup() |>
  select(-stat_sig_remaining) |>
  mutate(true_itt = 0.0)

# Plot it!
guess_itt_permuted_plot <- (
  ggplot(
    av_df_permuted_plot,
    aes(
      x = n,
      y = estimate,
      ymin = conf.low,
      ymax = conf.high,
      color = country,
      fill = country
    )
  ) +
  geom_line(linewidth = 0.5) +
  geom_ribbon(alpha = 0.3, color = NA) +
  geom_hline(
    aes(yintercept = true_itt),
    linetype = "dotted",
    inherit.aes = TRUE
  ) +
  facet_wrap(~ country, nrow = 2, scales = "free_x") +
  coord_cartesian(ylim = c(-0.25, 0.25)) +
  labs(
    x = "Sample size (number of respondents)",
    y = "Estimated intent-to-treat effect (permuted treatment)"
  ) +
  scale_fill_manual(
    values = c("USA" = "#698C7D", "India" = "#A44C3D")
  ) +
  scale_color_manual(
    values = c("USA" = "#698C7D", "India" = "#A44C3D")
  ) +
  guides(fill = "none", color = "none") +
  theme_minimal() +
  theme(
    panel.grid.minor = element_blank()
  )
)

ggsave(
  here::here("figures", "guess_reanalysis_permuted.png"),
  plot = guess_itt_permuted_plot,
  width = 4,
  height = 5,
  dpi = 500
)
