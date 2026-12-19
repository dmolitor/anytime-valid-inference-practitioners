suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(here)
  library(scales)
})

set.seed(419824)
source(here("analysis", "utils.R"))

## Type 1 error simulations -----------------------------------------------------------

# Run 1000 monte carlo sims

type1_seq <- 1:1000

type1_error_results <- lapply(
  type1_seq,
  function(i) {
    sequential_test(p = 0.5, n = 1005, burn_in = 6) |> mutate(i = i)
  }
)

# Calculate Type 1 error for both conventional (bad) and anytime-valid (good)

type1_error_df <- bind_rows(type1_error_results) |>
  arrange(i, which, n) |>
  group_by(i, which) |>
  mutate(
    stat_sig = as.integer(stat_sig),
    any_stat_sig = cumsum(stat_sig) > 0
  ) |>
  ungroup() |>
  summarize(type1_error = mean(any_stat_sig, na.rm = TRUE), .by = c(which, n)) |>
  filter(n >= 6) |> # These two lines account for the burn-in period of 5 samples
  mutate(peek = n - 5)

# Plot cumulative Type 1 error rates

type1_error_plot <- (
  ggplot(
    type1_error_df,
    aes(
      x = peek,
      y = type1_error,
      color = which,
      fill = which,
      group = which
    )
  ) +
  geom_line() +
  geom_hline(yintercept = 0.05, linetype = "dashed") +
  geom_text(
    aes(
      x = 0,
      y = 0.05,
      label = "Target Type I error rate: 5%",
      vjust = -0.7,
      hjust = -0.5
    ),
    size = 3.5,
    color = "black"
  ) +
  labs(
    x = "Number of peeks",
    y = "Cumulative Type I error rate",
    color = "Reject null if\nlikelihood ratio"
  ) +
  scale_y_continuous(labels = label_percent()) +
  scale_fill_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607")
  ) +
  scale_color_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607"),
    breaks = c("conventional", "av"),
    labels = c("av" = "ever exceeds 20", "conventional" = "ever exceeds 6.83")
  ) +
  guides(fill = "none") +
  theme_minimal() +
  theme(
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )
)

ggsave(
  here("figures", "figure1.png"),
  plot = type1_error_plot,
  height = 3,
  width = 6,
  dpi = 500
)
