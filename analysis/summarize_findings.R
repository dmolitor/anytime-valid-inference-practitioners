suppressPackageStartupMessages({
  library(dplyr)
  library(here)
  library(ggplot2)
  library(readr)
  library(scales)
})

tables_paths <- list.files(here("tables"))
paths <- tables_paths[grepl("_findings", tables_paths)]

# Import all findings tables
findings_df <- read_csv(here("tables", paths))

# Summarize findings
summary_findings <- findings_df |>
  mutate(
    pct_sample_saved = 1 - first_rejection_n/full_n,
    agree_rejected = case_when(
      fixed_rejected ~ fixed_rejected == av_rejected,
      TRUE ~ NA
    )
  ) |>
  mutate(
    pct_agree_inference = mean(fixed_rejected == av_rejected),
    pct_agree_rejected = mean(agree_rejected, na.rm = TRUE),
    mean_sample_saved = mean(pct_sample_saved, na.rm = TRUE)
  )

# Plot it!
(
  ggplot(
    summary_findings,
    aes(x = pct_sample_saved)
  ) +
  geom_histogram(aes(y = after_stat(density)), bins = 15) +
  geom_density(color = "blue", linewidth = 1) +
  scale_x_continuous(labels = label_percent()) +
  theme_minimal() +
  labs(x = "Sample saved", y = "Count")
)

# Summarize it
summarize(
  summary_findings,
  n_findings = n_distinct(finding),
  pct_agree_inference = first(pct_agree_inference),
  pct_agree_rejected = first(pct_agree_rejected),
  mean_sample_saved = first(mean_sample_saved)
)
