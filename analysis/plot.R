suppressPackageStartupMessages({
  library(dplyr)
  library(here)
  library(ggplot2)
  library(readr)
  library(scales)
  library(tidyr)
})

paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")

# Import all findings tables
findings_df <- read_csv(here("tables", "apsr", paths))

## Plot the proportion of point estimates marked as significant x p-value thresholds ##

rejection_thresholds <- findings_df |>
  select(study, finding, starts_with(c("fixed_rejected_", "av_rejected_"))) |>
  pivot_longer(
    cols = matches("^(av|fixed)_rejected_"),
    names_to = c("method", "p_value"),
    names_pattern = "^(av_rejected|fixed_rejected)_(.*)$",
    names_transform = list(p_value = as.numeric),
    values_to = "rejected"
  ) |>
  summarize(pct_rejected = mean(rejected), .by = c(method, p_value)) |>
  mutate(
    method = case_when(
      method == "av_rejected" ~ "Anytime-valid",
      TRUE ~ "Fixed-sample"
    )
  )

# Plot probability of rejection by p-value threshold
rejection_plot <- (
  ggplot(
    rejection_thresholds,
    aes(x = p_value, y = pct_rejected, color = method, group = method)
  ) +
  geom_line() +
  scale_x_continuous(
    transform = transform_log10(),
    labels = label_number(drop0trailing = TRUE)
  ) +
  scale_y_continuous(
    limits = c(0, 1),
    breaks = seq(0, 1, by = 0.2),
    labels = label_percent()
  ) +
  scale_color_manual(values = c("#70A288", "#C86341")) +
  theme_minimal() +
  theme(legend.position = "bottom") +
  labs(
    x = "p-value",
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

## --------------------------------------------------------------------------------- ##