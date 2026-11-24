suppressPackageStartupMessages({
  library(dplyr)
  library(here)
  library(ggplot2)
  library(readr)
  library(scales)
})

# Use "observed" for each study's reported threshold, or set a common alpha
# such as 0.1, 0.05, 0.01, or 0.001.
alpha_level <- "observed"

paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")

# Import all findings tables
findings_df <- read_csv(here("tables", "apsr", paths))

if (identical(alpha_level, "observed")) {
  findings_df <- findings_df |>
    mutate(
      selected_fixed_rejected = fixed_rejected,
      selected_av_rejected = av_rejected,
      sample_saved = 1 - first_rejection_n/full_n
    )
} else {
  alpha_label <- format(alpha_level, scientific = FALSE, trim = TRUE)
  findings_df <- findings_df |>
    mutate(
      selected_fixed_rejected = .data[[paste0("fixed_rejected_", alpha_label)]],
      selected_av_rejected = .data[[paste0("av_rejected_", alpha_label)]],
      sample_saved = .data[[paste0("sample_saved_", alpha_label)]]
    )
}

# Summarize findings
summary_findings <- findings_df |>
  mutate(
    agree_rejected = case_when(
      selected_fixed_rejected ~ selected_fixed_rejected == selected_av_rejected,
      TRUE ~ NA
    )
  ) |>
  mutate(
    pct_agree_inference = mean(
      selected_fixed_rejected == selected_av_rejected
    ),
    pct_agree_rejected = mean(agree_rejected, na.rm = TRUE),
    mean_sample_saved = mean(sample_saved, na.rm = TRUE),
    median_sample_saved = median(sample_saved, na.rm = TRUE)
  )

# Plot it!
sample_savings_plot <- (
  ggplot(
    summary_findings,
    aes(x = sample_saved)
  ) +
  geom_histogram(
    aes(y = after_stat(density)),
    color = "#595959",
    bins = 10
  ) +
  # geom_histogram(bins = 10) +
  geom_density(color = "#FB8B24", linewidth = 1) +
  geom_point(
    aes(y = rnorm(nrow(summary_findings), -0.2, 0.03)),
    color = "#595959",
    alpha = 0.1
  ) +
  geom_boxplot(
    aes(y = -0.2),
    color = "#595959",
    size = 0.6,
    width = 0.3,
    alpha = 0.1
  ) +
  scale_x_continuous(labels = label_percent()) +
  theme_minimal() +
  theme(panel.grid.minor.y = element_blank()) +
  labs(x = "Sample saved", y = "Density")
)
ggsave(
  here::here("figures", "sample_saved.png"),
  plot = sample_savings_plot,
  width = 5,
  height = 3,
  dpi = 500
)

# Summarize it
summarize(
  summary_findings,
  n_studies = n_distinct(study),
  n_findings = n_distinct(finding),
  pct_agree_inference = first(pct_agree_inference),
  pct_agree_rejected = first(pct_agree_rejected),
  mean_sample_saved = first(mean_sample_saved),
  median_sample_saved = first(median_sample_saved)
) |> glimpse()
