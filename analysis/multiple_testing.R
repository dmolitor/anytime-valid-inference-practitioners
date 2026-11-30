suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(ggplot2)
  library(readr)
  library(scales)
  library(tidyr)

  suppressMessages({ load_all() })
})

# Import all findings tables
paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")
findings_df <- read_csv(here("tables", "apsr", paths), show_col_types = FALSE) |>
  filter(alternative == "two.sided") |>
  select(-alternative)

# target_alphas <- c(0.001, 0.01, 0.05, 0.1)
target_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# Function to implement the e-Holm adjustment for controlled FWER with e-values.
# See Algorithm 1 in Vovk and Wang (2021, https://doi.org/10.1214/20-AOS2020)

e_holm_adjust <- function(e_values) {
  stopifnot(length(e_values) > 0 && all(!is.na(e_values)))
  e_values_df <- tibble(e_value = e_values, id = 1:length(e_values)) |>
    arrange(e_value)
  if (length(e_values) > 1) {
    # Calculate the adjusted e-values using pooled information
    e_values_adjusted <- vapply(
      2:length(e_values),
      function(idx) {
        e_value <- e_values_df$e_value[[idx]]
        cum_mean <- (cumsum(e_values_df$e_value[1:(idx - 1)]) + e_value) / (2:idx)
        return(min(cum_mean))
      },
      numeric(1)
    )
  } else {
    # If there's only one e-value, nothing changes
    e_values_adjusted <- NULL
  }
  # Select the minimum of the adjusted and original e-values
  e_values_df <- e_values_df |>
    mutate(
      e_value_adjusted = pmin(
        e_value,
        c(e_values_df$e_value[[1]], e_values_adjusted)
      )
    ) |>
    arrange(id)

  return(e_values_df$e_value_adjusted)
}

# Function to implement the base e-BH procedure for controlled FDR with e-values.
# See Proposition 1 in Wang and Ramdas (2022, https://doi.org/10.1111/rssb.12489).

e_bh_adjust <- function(e_values) {
  stopifnot(length(e_values) > 0 && all(!is.na(e_values)))
  # This chunk is basically equivalent to just calling p.adjust(1/e_values, method = "BH")
  e_values_df <- tibble(e_value = e_values, id = 1:length(e_values)) |>
    arrange(desc(e_value)) |>
    mutate(e_value_adjusted = (row_number()/n())*e_value) |>
    arrange(e_value) |>
    mutate(e_value_adjusted = cummax(e_value_adjusted)) |>
    arrange(id)
  return(e_values_df$e_value_adjusted)
}

## Adjust and plot with Holm/e-Holm ------------------------------------------------ ##

holm_df <- findings_df |>
  select(study, finding, fixed_p_value, av_final_p_value, av_final_e_value) |>
  group_by(study) |>
  mutate(
    e_value_holm = e_holm_adjust(av_final_e_value),
    av_p_value_holm = pmin(1, 1/e_value_holm),
    p_value_holm = p.adjust(fixed_p_value, method = "holm")
  ) |>
  ungroup()

# Add in rejection columns for each of the target significance levels
for (alpha in target_alphas) {
  holm_df <- holm_df |>
    mutate(
      "av_{alpha}" := av_p_value_holm <= alpha,
      "fixed_{alpha}" := p_value_holm <= alpha
    )
}

# Calculate the following: correction gap := (% rejected under fixed-N) - (% rejected under AV)
# for Holm correction vs. NO correction. Then finally summarize as:
# Gap delta (units are pp) := (Holm correction gap) - (No correction gap)
# := ((% rej. fixed-N Holm) - (% rej. fixed-N None)) - ((% rej. av Holm) - (% rej. av None))
holm_comparison_df <- holm_df |>
  select(
    study,
    finding,
    fixed_p_value,
    av_final_p_value,
    p_value_holm,
    av_p_value_holm
  ) |>
  rename(
    fixed_none = fixed_p_value,
    av_none = av_final_p_value,
    fixed_holm = p_value_holm,
    av_holm = av_p_value_holm
  ) |>
  pivot_longer(
    cols = c(fixed_none, av_none, fixed_holm, av_holm),
    names_to = c("method", "correction"),
    names_sep = "_",
    values_to = "p_value"
  ) |>
  crossing(significance_level = target_alphas) |>
  mutate(rejected = p_value < significance_level) |>
  group_by(correction, significance_level, method) |>
  summarize(
    pct_rejected = mean(rejected),
    .groups = "drop"
  ) |>
  pivot_wider(
    names_from = method,
    values_from = pct_rejected
  ) |>
  mutate(rejection_gap = fixed - av)

holm_gap_df <- holm_comparison_df |>
  select(correction, significance_level, rejection_gap) |>
  pivot_wider(
    names_from = correction,
    values_from = rejection_gap
  ) |>
  mutate(change_in_gap = holm - none)

annotation_alphas <- c(0.001, 0.01, 0.05, 0.1)

holm_annotation_df <- bind_rows(lapply(
  annotation_alphas,
  \(alpha) holm_gap_df |>
    slice_min(
      order_by = abs(significance_level - alpha),
      n = 1,
      with_ties = FALSE
    ) |>
    mutate(target_alpha = alpha, .before = 1)
)) |>
  mutate(
    advantage = -change_in_gap,
    label = paste0(
      "e-Holm retains\n",
      label_number(accuracy = 0.1)(100 * advantage),
      " pp more"
    ),
    label_x = c(0.0014, 0.006, 0.03, 0.067),
    label_y = c(0.025, 0.068, 0.042, 0.09),
    arrow_x = c(0.0013, 0.0075, 0.037, 0.077),
    arrow_y = c(0.021, 0.064, 0.046, 0.084)
  )

# Plot it!
holm_correction_gap_plot <- (
  ggplot(
    holm_gap_df |> filter(significance_level >= 0.001),
    aes(x = significance_level, y = -change_in_gap)
  ) +
  geom_step() +
  geom_curve(
    data = holm_annotation_df,
    aes(
      x = arrow_x,
      y = arrow_y,
      xend = target_alpha,
      yend = advantage
    ),
    inherit.aes = FALSE,
    curvature = -0.1,
    color = "black",
    linewidth = 0.3,
    arrow = arrow(
      length = unit(0.04, "inches"),
      angle = 35,
      type = "open"
    )
  ) +
  geom_text(
    data = holm_annotation_df,
    aes(
      x = label_x,
      y = label_y,
      label = label
    ),
    inherit.aes = FALSE,
    color = "black",
    size = 2.2,
    lineheight = 0.9
  ) +
  geom_point(
    data = holm_annotation_df,
    aes(
      x = target_alpha,
      y = advantage,
      color = factor(target_alpha)
    ),
    inherit.aes = FALSE,
    size = 2
  ) +
  theme_minimal() +
  # Common rejection thresholds: alpha = (0.001, 0.01, 0.05, 0.1) ###
  geom_vline(xintercept = 0.1, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.11,
      y = Inf,
      label = "+",
      hjust = -0.1
    ),
    vjust = 6.8,
    size = 3.2,
    na.rm = TRUE,
    color = "black"
  ) +
  geom_vline(xintercept = 0.05, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.055,
      y = Inf,
      label = "*",
      hjust = -0.1
    ),
    vjust = 5,
    size = 5,
    na.rm = TRUE,
    color = "black"
  ) +
  geom_vline(xintercept = 0.01, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.011,
      y = Inf,
      label = "**",
      hjust = -0.1
    ),
    vjust = 5,
    size = 5,
    na.rm = TRUE,
    color = "black"
  ) +
  geom_vline(xintercept = 0.001, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.0011,
      y = Inf,
      label = "***",
      hjust = -0.1
    ),
    vjust = 5,
    size = 5,
    na.rm = TRUE,
    color = "black"
  ) +
  #######
  scale_x_continuous(
    transform = transform_log10(),
    labels = label_number(drop0trailing = TRUE)
  ) +
  scale_y_continuous(limits = c(0, 0.1), labels = label_percent(accuracy = 0.1)) +
  scale_color_manual(
    values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b"),
    guide = "none"
  ) +
  labs(
    x = expression(paste("Significance level (", alpha, ")")),
    y = "e-Holm vs. Holm rejection gap (pp)"
  )
)

suppressWarnings({
  ggsave(
    here("figures", "holm_correction_gap.png"),
    plot = holm_correction_gap_plot,
    width = 5,
    height = 3,
    dpi = 500
  )
})
