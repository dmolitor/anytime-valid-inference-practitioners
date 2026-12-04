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

paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")

# Import all findings tables
findings_df <- read_csv(here("tables", "apsr", paths))

target_alphas <- c(0.001, 0.01, 0.05, 0.1)

## Plot probability of rejection by significance level ----------------------------- ##

rejection_df_long <- findings_df |>
  select(study, finding, starts_with(c("fixed_rejected_", "av_rejected_"))) |>
  pivot_longer(
    cols = matches("^(av|fixed)_rejected_"),
    names_to = c("method", "p_value"),
    names_pattern = "^(av_rejected|fixed_rejected)_(.*)$",
    names_transform = list(p_value = as.numeric),
    values_to = "rejected"
  )

rejection_thresholds <- rejection_df_long |>
  summarize(pct_rejected = mean(rejected), .by = c(method, p_value)) |>
  mutate(
    method = case_when(
      method == "av_rejected" ~ "Anytime-valid",
      TRUE ~ "Fixed-sample"
    )
  )

rejection_plot <- (
  ggplot(
    rejection_thresholds,
    aes(x = p_value, y = pct_rejected, color = method, group = method)
  ) +
  geom_line() +
  # Common rejection thresholds: alpha = (0.001, 0.01, 0.05, 0.1) ###
  geom_vline(xintercept = 0.1, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.11,
      y = Inf,
      label = "+",
      hjust = -0.1
    ),
    vjust = 8.365,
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
    vjust = 6,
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
    vjust = 6,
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
    vjust = 6,
    size = 5,
    na.rm = TRUE,
    color = "black"
  ) +
  #######
  scale_x_continuous(
    transform = transform_log10(),
    labels = label_number(drop0trailing = TRUE)
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.2),
    labels = label_percent()
  ) +
  scale_color_manual(values = c("#3a86ff", "#fb5607")) +
  theme_minimal() +
  theme(legend.position = "bottom") +
  labs(
    x = expression(paste("Significance level (", alpha, "); log scale")),
    y = "Percent of estimates marked significant",
    color = "",
    group = ""
  )
)

ggsave(
  here("figures", "pvalue_reject_curve.png"),
  plot = rejection_plot,
  width = 5,
  height = 4,
  dpi = 500
)

## Plot Pr(AV rejects | Fixed-N rejects) ------------------------------------------- ##

conditional_reject_df <- rejection_df_long |>
  filter(method == "fixed_rejected") |>
  left_join(
    rejection_df_long |>
      filter(method == "av_rejected") |>
      rename(rejected_av = rejected) |>
      select(-method),
    by = c("study", "finding", "p_value"),
    relationship = "one-to-one"
  ) |>
  filter(rejected) |>
  summarize(pct_rejected_conditional = mean(rejected_av), .by = p_value)

conditional_rejection_plot <- (
  ggplot(
    conditional_reject_df |>
      filter(p_value >= 0.00097),
    aes(x = p_value, y = pct_rejected_conditional)
  ) +
  geom_line(group = 1) +
  # Common rejection thresholds: alpha = (0.001, 0.01, 0.05, 0.1) ###
  geom_vline(xintercept = 0.1, linetype = "dotted") +
  geom_text(
    aes(
      x = 0.11,
      y = Inf,
      label = "+",
      hjust = -0.1
    ),
    vjust = 16.1,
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
    vjust = 11,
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
    vjust = 11,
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
    vjust = 11,
    size = 5,
    na.rm = TRUE,
    color = "black"
  ) +
  #######
  scale_x_continuous(
    breaks = c(0.001, 0.01, 0.05, 0.1),
    transform = transform_log10(),
    labels = label_number(drop0trailing = TRUE)
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.25),
    labels = label_percent()
  ) +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    panel.grid.minor.x = element_blank()
  ) +
  labs(
    x = expression(paste("Significance level (", alpha, "); log scale")),
    y = "Fixed-sample findings recovered"
  )
)

ggsave(
  here("figures", "pvalue_conditional_reject_curve.png"),
  plot = conditional_rejection_plot,
  width = 5,
  height = 3,
  dpi = 500
)

## At each sample size, plot the fraction of fixed-N discoveries found by AV ------- ##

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
      "with only 1/2 of the full sample size",
      sep = "\n"
    ),
    hjust = 0,
    color = "black",
    size = 2.5
  ) +
  labs(
    x = "Fraction of full sample observed",
    y = "Fraction of findings identified",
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
  here("figures", "findings_recovered_sample_size.png"),
  plot = recovery_curve_plot,
  width = 5.5,
  height = 3,
  dpi = 500
)

## At common significance levels, plot the distribution of sample savings ---------- ##

sample_savings_df <- recovery_input |>
  inner_join(
    alpha_lookup,
    by = "alpha",
    relationship = "many-to-one"
  ) |>
  transmute(
    study,
    finding,
    target_alpha = factor(
      target_alpha,
      levels = target_alphas
    ),
    full_n,
    first_rejection_n,
    recovered = !is.na(first_rejection_n),
    sample_saved = 1 - first_rejection_fraction
  ) |>
  arrange(study, finding)

sample_savings_plot_df <- sample_savings_df |>
  filter(recovered)

sample_savings_annotation_df <- sample_savings_df |>
  summarize(pct_recovered = mean(recovered), .by = target_alpha) |>
  transmute(
    target_alpha,
    label = paste0(
      "Fixed-N findings detected: ",
      label_percent(accuracy = 1)(pct_recovered)
    )
  )

# Plot it

sample_savings_plot <- (
  ggplot(
    sample_savings_plot_df,
    aes(
      x = sample_saved,
      y = factor(target_alpha),
      color = factor(target_alpha),
      fill = factor(target_alpha)
    )
  ) +
  geom_beeswarm(alpha = 0.2, method = "center", orientation = "y") +
  geom_boxplot(size = 0.6, alpha = 0.3)  +
  geom_text(
    data = sample_savings_annotation_df,
    aes(
      x = 0.005,
      y = target_alpha,
      label = label
    ),
    inherit.aes = FALSE,
    nudge_y = 0.45,
    hjust = 0,
    color = "black",
    size = 2.5
  ) +
  scale_x_continuous(labels = label_percent()) +
  scale_color_manual(values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")) +
  scale_fill_manual(values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")) +
  theme_minimal() +
  theme(legend.position = "none") +
  labs(
    x = "Sample savings",
    y = expression(paste("Significance level (", alpha, ")"))
  )
)

ggsave(
  here("figures", "sample_savings.png"),
  plot = sample_savings_plot,
  width = 5,
  height = 4,
  dpi = 500
)

## At common significance levels, calculate estimate stability at detection -------- ##

estimate_stability_alphas <- c(0.001, 0.01, 0.05, 0.1)

estimate_stability_df <- findings_df |>
  select(
    study,
    finding,
    fixed_estimate,
    fixed_std_error,
    full_n,
    matches(
      "^(fixed_rejected|first_rejection_n|first_rejection_estimate)_"
    )
  ) |>
  pivot_longer(
    cols = matches(
      "^(fixed_rejected|first_rejection_n|first_rejection_estimate)_"
    ),
    names_to = c(".value", "alpha"),
    names_pattern = paste0(
      "^(fixed_rejected|first_rejection_n|first_rejection_estimate)",
      "_(.*)$"
    ),
    names_transform = list(alpha = as.numeric)
  ) |>
  inner_join(
    alpha_lookup,
    by = "alpha",
    relationship = "many-to-one"
  ) |>
  filter(target_alpha %in% estimate_stability_alphas) |>
  filter(fixed_rejected, !is.na(first_rejection_n)) |>
  transmute(
    study,
    finding,
    target_alpha = factor(
      target_alpha,
      levels = estimate_stability_alphas
    ),
    full_n,
    first_rejection_n,
    sample_saved = 1 - first_rejection_n / full_n,
    fixed_estimate,
    first_rejection_estimate,
    fixed_std_error,
    standardized_change = (
      first_rejection_estimate - fixed_estimate
    ) / fixed_std_error,
    absolute_standardized_change = abs(standardized_change)
  ) |>
  arrange(study, finding)

# Construct mirrored histograms centered on each significance level
estimate_stability_breaks <- seq(-4, 4, by = 0.25)

estimate_stability_histogram_df <- estimate_stability_df |>
  filter(between(standardized_change, -4, 4)) |>
  mutate(
    bin = cut(
      standardized_change,
      breaks = estimate_stability_breaks,
      include.lowest = TRUE
    ),
    bin_index = as.integer(bin)
  ) |>
  count(target_alpha, bin_index, name = "bin_count") |>
  complete(
    target_alpha,
    bin_index = seq_len(length(estimate_stability_breaks) - 1),
    fill = list(bin_count = 0)
  ) |>
  mutate(
    xmin = estimate_stability_breaks[bin_index],
    xmax = estimate_stability_breaks[bin_index + 1],
    y = as.numeric(target_alpha),
    half_height = 0.42 * bin_count / max(bin_count),
    ymin = y - half_height,
    ymax = y + half_height,
    .by = target_alpha
  )

# Plot it
estimate_stability_plot <- (
  ggplot(
    estimate_stability_df,
    aes(
      x = standardized_change,
      y = as.numeric(target_alpha),
      group = target_alpha,
      color = factor(target_alpha),
      fill = factor(target_alpha)
    )
  ) +
  geom_vline(xintercept = 0, linetype = "dotted") +
  geom_rect(
    data = estimate_stability_histogram_df,
    aes(
      xmin = xmin,
      xmax = xmax,
      ymin = ymin,
      ymax = ymax,
      fill = factor(target_alpha)
    ),
    inherit.aes = FALSE,
    color = "white",
    linewidth = 0.2,
    alpha = 0.35
  ) +
  geom_boxplot(
    width = 0.4,
    size = 0.6,
    alpha = 0.2,
    outlier.shape = NA,
    orientation = "y"
  ) +
  coord_cartesian(xlim = c(-4, 4)) +
  scale_x_continuous(breaks = -4:4) +
  scale_y_continuous(
    breaks = seq_along(estimate_stability_alphas),
    labels = as.character(estimate_stability_alphas),
    limits = c(0.55, length(estimate_stability_alphas) + 0.45),
    expand = expansion(mult = 0)
  ) +
  scale_color_manual(values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")) +
  scale_fill_manual(values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")) +
  theme_minimal() +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank()
  ) +
  labs(
    x = "Change in point estimate (in SEs)",
    y = expression(paste("Significance level (", alpha, ")"))
  )
)

ggsave(
  here("figures", "estimate_stability.png"),
  plot = estimate_stability_plot,
  width = 5,
  height = 4,
  dpi = 500
)

# Alternate plot

# estimate_stability_histogram_plot <- (
#   ggplot(
#     estimate_stability_df |>
#       filter(between(standardized_change, -4, 4)),
#     aes(
#       x = standardized_change,
#       color = factor(target_alpha),
#       fill = factor(target_alpha)
#     )
#   ) +
#   geom_histogram(
#     aes(y = after_stat(density)),
#     binwidth = 0.25,
#     boundary = 0,
#     alpha = 0.3,
#     color = "white"
#   ) +
#   geom_density(
#     linewidth = 0.7,
#     alpha = 0
#   ) +
#   geom_vline(
#     xintercept = 0,
#     linetype = "dotted"
#   ) +
#   facet_wrap(
#     ~ target_alpha,
#     ncol = 1,
#     scales = "free_y",
#     labeller = labeller(
#       target_alpha = \(x) paste0("\u03b1 = ", x)
#     )
#   ) +
#   scale_x_continuous(
#     limits = c(-4, 4),
#     breaks = -4:4
#   ) +
#   scale_color_manual(
#     values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")
#   ) +
#   scale_fill_manual(
#     values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")
#   ) +
#   theme_minimal() +
#   theme(
#     legend.position = "none",
#     panel.grid.minor = element_blank()
#   ) +
#   labs(
#     x = "Change in point estimate (in SEs)",
#     y = "Density"
#   )
# )

## Compare fixed-sample and anytime-valid evidence categories ---------------------- ##
## NOTE: Every finding is lumped into the minimum significance threshold it
## satisfies. E.g. the 0.05 column is the set of fixed-N findings that are _NOT_
## significant at the 0.01 level, but _ARE_ significant at the 0.05 level. So
## basically, each column indicates a marginal decrease in evidentiary level.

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
  count(
    fixed_rejection_threshold,
    av_rejection_threshold,
    name = "n_findings",
    .drop = FALSE
  ) |>
  mutate(
    pct_findings = n_findings / sum(n_findings),
    .by = fixed_rejection_threshold
  )

# Plot it

gradient <- colour_ramp(
  c("#fb5607", "#3a86ff")
)

rejection_threshold_heatmap <- (
  ggplot(
    rejection_threshold_heatmap_df,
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
    midpoint = 0.4,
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
    drop = FALSE,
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
    y = expression(paste("Anytime-valid rejection threshold (", alpha, ")")),
    x = expression(paste("Fixed-sample rejection threshold (", alpha, ")"))
  )
)

ggsave(
  here("figures", "rejection_matrix.png"),
  plot = rejection_threshold_heatmap,
  width = 4,
  height = 4,
  dpi = 500
)

# Alternate rejection matrix plot

rejection_threshold_heatmap_df_alt <- rejection_threshold_df |>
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

rejection_threshold_heatmap_alt <- (
  ggplot(
    rejection_threshold_heatmap_df_alt |>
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
    y = expression(paste("Anytime-valid rejection threshold (", alpha, ")")),
    x = expression(paste("Fixed-sample rejection threshold (", alpha, ")"))
  )
)

ggsave(
  here("figures", "rejection_matrix_alt.png"),
  plot = rejection_threshold_heatmap_alt,
  width = 4,
  height = 4,
  dpi = 500
)

# # Alternate plot 1

# alpha_labeller <- as_labeller(
#   \(x) paste0('"Significance level: " * alpha == ', x),
#   default = label_parsed
# )

# sample_savings_alt_plot <- (
#   ggplot(
#     sample_savings_plot_df,
#     aes(
#       x = sample_saved,
#       color = factor(target_alpha)
#     )
#   ) +
#   geom_histogram(
#     aes(y = after_stat(density)),
#     color = "#595959",
#     fill = "#595959",
#     bins = 10
#   ) +
#   geom_density(
#     linewidth = 1,
#     alpha = 0
#   ) +
#   geom_point(
#     aes(y = rnorm(nrow(sample_savings_plot_df), -0.2, 0.03)),
#     alpha = 0.1
#   ) +
#   geom_boxplot(
#     aes(y = -0.2),
#     size = 0.6,
#     width = 0.3,
#     alpha = 0.1
#   ) +
#   facet_wrap(
#     ~ target_alpha,
#     ncol = 1,
#     labeller = alpha_labeller
#   ) +
#   scale_x_continuous(labels = label_percent()) +
#   scale_color_manual(
#     values = c("#3a86ff", "#8338ec", "#fb5607", "#ffbe0b")
#   ) +
#   theme_minimal() +
#   theme(panel.grid.minor.y = element_blank(), legend.position = "none") +
#   labs(x = "Sample saved", y = "Density")
# )
# ggsave(
#   here::here("figures", "sample_savings_alt.png"),
#   plot = sample_savings_alt_plot,
#   width = 4,
#   height = 8,
#   dpi = 500
# )
