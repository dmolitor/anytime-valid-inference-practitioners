suppressPackageStartupMessages({
  library(ggbeeswarm)
  library(dplyr)
  library(here)
  library(ggplot2)
  library(ggtext)
  library(readr)
  library(scales)
  library(tidyr)
})

# Import all findings tables
paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")
findings_df <- read_csv(here("tables", "apsr", paths), show_col_types = FALSE)

target_alphas <- c(0.001, 0.01, 0.05, 0.1)

## Figure 3 ------------------------------------------------------------------------ ##

recovery_input <- findings_df |>
  select(
    study,
    finding,
    full_n,
    matches("^(fixed_rejected|first_rejection_n)_")
  ) |>
  pivot_longer(
    cols = matches("^(fixed_rejected|first_rejection_n)_"),
    names_to = c(".value", "alpha"),
    names_pattern = "^(fixed_rejected|first_rejection_n)_(.*)$",
    names_transform = list(alpha = as.numeric)
  ) |>
  mutate(
    first_rejection_fraction = first_rejection_n / full_n
  ) |>
  filter(fixed_rejected) |>
  arrange(study, alpha)

# Construct the fraction of discoveries for every significance level

sample_fraction_grid <- seq(0, 1, by = 0.01)

recovery_curves <- recovery_input |>
  group_by(alpha) |>
  reframe(
    sample_fraction = sample_fraction_grid,
    pct_recovered = vapply(
      sample_fraction_grid,
      \(fraction) mean(
        !is.na(first_rejection_fraction) &
          first_rejection_fraction <= fraction
      ),
      numeric(1)
    ),
    n_fixed_findings = n()
  )

alpha_lookup <- bind_rows(lapply(
  target_alphas,
  \(target) {
    recovery_curves |>
      distinct(alpha) |>
      slice_min(
        order_by = abs(alpha - .env$target),
        n = 1,
        with_ties = FALSE
      ) |>
      mutate(target_alpha = target, .before = 1)
  }
))

# For common significance levels, calculate discovery curves

recovery_plot_df <- recovery_curves |>
  inner_join(alpha_lookup, by = "alpha")

# Plot it

recovery_curve_plot <- (
  ggplot(
    recovery_plot_df,
    aes(
      x = sample_fraction,
      y = pct_recovered,
      color = factor(target_alpha),
      group = factor(target_alpha)
    )
  ) +
  geom_line() +
  annotate(
    "curve",
    x = 0.555,
    y = 0.345,
    xend = 0.51,
    yend = 0.47,
    curvature = -0.1,
    color = "black",
    linewidth = 0.3,
    arrow = arrow(
      length = unit(0.04, "inches"),
      angle = 35,
      type = "open"
    )
  ) +
  annotate(
    "text",
    x = 0.56,
    y = 0.3,
    label = paste(
      "50% of fixed-sample findings recovered",
      "with only half of the full sample size",
      sep = "\n"
    ),
    hjust = 0,
    color = "black",
    size = 2.5
  ) +
  labs(
    x = "Percent of full sample observed",
    y = "Percent of findings recovered",
    color = expression(alpha),
    group = ""
  ) +
  theme_minimal() +
  theme(panel.grid.minor.x = element_blank()) +
  scale_x_continuous(labels = label_percent()) +
  scale_y_continuous(labels = label_percent()) +
  scale_color_manual(
    values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")
  )
)

ggsave(
  here("figures", "figure3.png"),
  plot = recovery_curve_plot,
  width = 5.5,
  height = 3,
  dpi = 500
)

## Figure 5 ------------------------------------------------------------------------ ##

## NOTE: Every finding is lumped into the minimum significance threshold it
## satisfies. E.g. the 0.05 column is the set of fixed-N findings that are _NOT_
## significant at the 0.01 level, but _ARE_ significant at the 0.05 level. So
## basically, each column indicates a marginal decrease in evidentiary level.

rejection_df_long <- findings_df |>
  select(study, finding, starts_with(c("fixed_rejected_", "av_rejected_"))) |>
  pivot_longer(
    cols = matches("^(av|fixed)_rejected_"),
    names_to = c("method", "p_value"),
    names_pattern = "^(av_rejected|fixed_rejected)_(.*)$",
    names_transform = list(p_value = as.numeric),
    values_to = "rejected"
  )

av_rejection_threshold_df <- rejection_df_long |>
  filter(method == "av_rejected") |>
  rename(alpha = p_value) |>
  inner_join(
    alpha_lookup,
    by = "alpha",
    relationship = "many-to-one"
  ) |>
  summarize(
    av_rejection_threshold = if (any(rejected)) {
      min(target_alpha[rejected])
    } else {
      NA_real_
    },
    .by = c(study, finding)
  )

rejection_threshold_df <- findings_df |>
  transmute(
    study,
    finding,
    fixed_rejection_threshold = case_when(
      fixed_p_value < 0.001 ~ 0.001,
      fixed_p_value < 0.01 ~ 0.01,
      fixed_p_value < 0.05 ~ 0.05,
      fixed_p_value < 0.1 ~ 0.1,
      TRUE ~ NA_real_
    )
  ) |>
  filter(!is.na(fixed_rejection_threshold)) |>
  left_join(
    av_rejection_threshold_df,
    by = c("study", "finding"),
    relationship = "one-to-one"
  ) |>
  mutate(
    fixed_rejection_threshold = factor(
      fixed_rejection_threshold,
      levels = target_alphas
    ),
    av_rejection_threshold = if_else(
      is.na(av_rejection_threshold),
      "> 0.1",
      format(
        av_rejection_threshold,
        scientific = FALSE,
        trim = TRUE
      )
    ),
    av_rejection_threshold = factor(
      av_rejection_threshold,
      levels = c(
        "0.001",
        "0.010",
        "0.050",
        "0.100",
        "> 0.1"
      )
    )
  ) |>
  arrange(study, finding)

rejection_threshold_heatmap_df <- rejection_threshold_df |>
  mutate(
    av_0.001 = case_when(av_rejection_threshold == "0.001" ~ TRUE, TRUE ~ FALSE),
    av_0.01 = case_when(av_rejection_threshold %in% c("0.001", "0.010") ~ TRUE, TRUE ~ FALSE),
    av_0.05 = case_when(av_rejection_threshold %in% c("0.001", "0.010", "0.050") ~ TRUE, TRUE ~ FALSE),
    av_0.1 = case_when(av_rejection_threshold %in% c("0.001", "0.010", "0.050", "0.100") ~ TRUE, TRUE ~ FALSE),
    `av_> 0.1` = TRUE,
    fixed_0.001 = case_when(fixed_rejection_threshold == "0.001" ~ TRUE, TRUE ~ FALSE),
    fixed_0.01 = case_when(fixed_rejection_threshold %in% c("0.001", "0.01") ~ TRUE, TRUE ~ FALSE),
    fixed_0.05 = case_when(fixed_rejection_threshold %in% c("0.001", "0.01", "0.05") ~ TRUE, TRUE ~ FALSE),
    fixed_0.1 = case_when(fixed_rejection_threshold %in% c("0.001", "0.01", "0.05", "0.1") ~ TRUE, TRUE ~ FALSE),
  ) |>
  pivot_longer(
    cols = fixed_0.001:fixed_0.1,
    names_to = c("method_fixed", "level_fixed"),
    names_pattern = "(.*)_(.*)",
    values_to = "rejected_fixed"
  ) |>
  pivot_longer(
    cols = av_0.001:`av_> 0.1`,
    names_to = c("method_av", "level_av"),
    names_pattern = "(.*)_(.*)",
    values_to = "rejected_av"
  ) |>
  mutate(rejected = rejected_fixed & rejected_av) |>
  summarize(
    pct_findings = sum(rejected)/sum(rejected_fixed),
    n_findings = sum(rejected),
    total = n(),
    .by = c(level_fixed, level_av)
  ) |>
  mutate(
    fixed_rejection_threshold = factor(
      level_fixed,
      levels = c("0.001", "0.01", "0.05", "0.1")
    ),
    av_rejection_threshold = factor(
      level_av,
      levels = c("0.001", "0.01", "0.05", "0.1", "> 0.1")
    ),
    level_fixed = NULL,
    level_av = NULL,
    # Make the heatmap an upper triangle matrix. Delete for full matrix
    pct_findings = case_when(
      as.integer(av_rejection_threshold) < as.integer(fixed_rejection_threshold) ~ NA,
      TRUE ~ pct_findings
    ),
    n_findings = case_when(
      as.integer(av_rejection_threshold) < as.integer(fixed_rejection_threshold) ~ NA,
      TRUE ~ n_findings
    )
  )

# Plot it!

gradient <- colour_ramp(
  c("#fb5607", "#3a86ff")
)

rejection_threshold_heatmap <- (
  ggplot(
    rejection_threshold_heatmap_df |>
      filter(
        !is.na(pct_findings),
        av_rejection_threshold != "> 0.1"
      ),
    aes(
      y = av_rejection_threshold,
      x = fixed_rejection_threshold,
      fill = pct_findings
    )
  ) +
  geom_tile(
    color = "white",
    linewidth = 0.5
  ) +
  geom_richtext(
    aes(
      label = paste0(
        label_percent(
          accuracy = 1
        )(pct_findings),
        "<br><span style='font-size:8pt'>(N = ",
        n_findings,
        ")</span>"
      )
    ),
    color = "white",
    fill = NA,
    label.color = NA,
    size = 4,
    lineheight = 0.9
  ) +
  scale_fill_gradient2(
    low = "#3a86ff",
    mid = gradient(0.5),
    high = "#fb5607",
    midpoint = 0.8,
    labels = label_percent()
  ) +
  scale_x_discrete(
    drop = FALSE,
    labels = \(x) {
      x <- sub("0+$", "", x)
      sub("[.]$", "", x)
    }
  ) +
  scale_y_discrete(
    drop = TRUE,
    labels = \(x) {
      x <- sub("0+$", "", x)
      sub("[.]$", "", x)
    }
  ) +
  coord_equal() +
  theme_minimal() +
  theme(
    panel.grid = element_blank(),
    legend.position = "none"
  ) +
  labs(
    y = expression(paste("Anytime-valid significance level (", alpha, ")")),
    x = expression(paste("Fixed-sample significance level (", alpha, ")"))
  )
)

ggsave(
  here("figures", "figure5.png"),
  plot = rejection_threshold_heatmap,
  width = 4,
  height = 4,
  dpi = 500
)
