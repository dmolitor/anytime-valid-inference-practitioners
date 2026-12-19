suppressPackageStartupMessages({
  library(dplyr)
  library(ggplot2)
  library(here)
  library(scales)
  library(readr)
})

power_df_plot <- read_csv(here("tables", "figure2.csv"), show_col_types = FALSE)

# Plot power curves

power_plot <- (
  ggplot(
    power_df_plot |> filter(p < 0.5),
    aes(
      x = p,
      y = power,
      color = method,
      fill = method,
      group = method
    )
  ) +
  # Use super minimal smoothing on the curves to avoid jaggedness from Monte Carlo error
  geom_line(
    linewidth = 0.5,
    # span = 0.2,
    # se = FALSE,
    # method = "loess",
    # formula = y ~ x
  ) +
  geom_line(
    data = power_df_plot |> filter(p > 0.5),
    mapping = aes(
      x = p,
      y = power,
      color = method,
      group = method
    ),
    linewidth = 0.5,
    # method = "loess",
    # formula = y ~ x,
    # span = 0.2,
    # se = FALSE,
    inherit.aes = FALSE
  ) +
  labs(x = expression(pi), y = "Power", color = "", group = "") +
  scale_y_continuous(
    labels = label_percent(),
    breaks = c(0, 0.05, 0.25, 0.5, 0.75, 1)
  ) +
  scale_fill_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607")
  ) +
  scale_color_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607"),
    labels = c("av" = "Anytime-valid", "conventional" = "Conventional")
  ) +
  theme_minimal() +
  guides(fill = "none") +
  theme(
    legend.position = "bottom",
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )
)

ggsave(
  here("figures", "figure2.png"),
  plot = power_plot,
  height = 3.5,
  width = 4.5,
  dpi = 500
)
