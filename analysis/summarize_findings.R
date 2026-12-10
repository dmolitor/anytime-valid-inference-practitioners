suppressPackageStartupMessages({
  library(dplyr)
  library(here)
  library(readr)
})

# Import all findings tables
paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$")
findings_df <- read_csv(here("tables", "apsr", paths))

# Summarize it
summarize(
  findings_df,
  n_studies = n_distinct(study),
  n_findings = n_distinct(finding)
)

findings_df |>
  summarize(n_findings = n_distinct(finding), .by = study) |>
  pull(n_findings) |>
  boxplot(notch = FALSE, outline = FALSE)
