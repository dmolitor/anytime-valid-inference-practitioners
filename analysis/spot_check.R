suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(ggplot2)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})

# Parameters -------------------------------------------------------------------------

spot_check_alpha <- 0.05003203
n_spot_checks <- 50
sample_savings_threshold <- 0.70
set.seed(580139)

# Select high-savings studies ---------------------------------------------------------

alpha_label <- format(
  spot_check_alpha,
  scientific = FALSE,
  trim = TRUE
)
fixed_rejected_column <- paste0("fixed_rejected_", alpha_label)
av_rejected_column <- paste0("av_rejected_", alpha_label)
first_rejection_column <- paste0("first_rejection_n_", alpha_label)

table_paths <- list.files(
  here("tables", "apsr"),
  pattern = "[.]csv$",
  full.names = TRUE
)

# Collect all findings into a single dataframe
all_findings <- bind_rows(lapply(
  table_paths,
  function(path) {
    read_csv(path, show_col_types = FALSE) |>
      mutate(script = sub("[.]csv$", "", basename(path)))
  }
)) |>
  transmute(
    script,
    study,
    finding,
    fixed_rejected = .data[[fixed_rejected_column]],
    av_rejected = .data[[av_rejected_column]],
    first_rejection_n = .data[[first_rejection_column]],
    full_n,
    sample_saved = 1 - first_rejection_n / full_n
  )

findings <- all_findings |>
  filter(fixed_rejected, av_rejected, !is.na(sample_saved))

study_savings <- findings |>
  group_by(script) |>
  summarize(
    study = first(study),
    n_significant_findings = n(),
    mean_sample_saved = mean(sample_saved),
    max_sample_saved = max(sample_saved),
    .groups = "drop"
  ) |>
  left_join(
    count(all_findings, script, name = "n_total_findings"),
    by = "script"
  ) |>
  relocate(n_total_findings, .after = study) |>
  arrange(desc(max_sample_saved))

# Sample studies above the sample-savings threshold.
sampled_studies <- study_savings |>
  filter(mean_sample_saved >= sample_savings_threshold)

# Re-run and plot a complete study ----------------------------------------------------

av_collector <- new.env(parent = emptyenv())

spot_check_study <- function(
  index,
  plot_findings = c("all", "significant")
) {
  plot_findings <- match.arg(plot_findings)
  if (index > nrow(sampled_studies)) return(invisible(NULL))

  script <- sampled_studies$script[[index]]
  study <- sampled_studies$study[[index]]
  av_collector[[script]] <- NULL

  old_options <- options(
    avdata.av_collector = av_collector,
    avdata.av_collector_key = script
  )
  on.exit(options(old_options), add = TRUE)

  analysis_environment <- new.env(parent = globalenv())
  analysis_environment$write_csv <- function(...) invisible(NULL)
  analysis_environment$analyze_spec <- function(...) {
    arguments <- list(...)
    arguments$alpha <- spot_check_alpha
    do.call(
      getFromNamespace("analyze_spec", "avdata"),
      arguments
    )
  }

  source(
    here("analysis", "apsr", paste0(script, ".R")),
    local = analysis_environment,
    echo = FALSE
  )

  results <- av_collector[[script]]
  if (plot_findings == "significant") {
    significant_findings <- findings |>
      filter(.data$script == .env$script) |>
      pull(finding)
    results <- results |>
      filter(finding %in% significant_findings)
  }

  class(results) <- c("avresults", class(results))
  attr(results, "group") <- "finding"
  attr(results, "cluster") <- NULL
  attr(results, "alpha") <- spot_check_alpha

  facet_ncol <- if (n_distinct(results$finding) <= 3) 1 else 2
  facet_label_width <- 30

  study_plot <- plot(results) +
    facet_wrap(
      ~finding,
      ncol = facet_ncol,
      scales = "free_x",
      labeller = label_wrap_gen(width = facet_label_width)
    ) +
    geom_hline(yintercept = 0, linetype = "dotted") +
    labs(
      title = study,
      x = "Sequential sample size"
    ) +
    theme(strip.text = element_text(lineheight = 0.9))

  print(study_plot)
  invisible(study_plot)
}

# Spot check 01 ----------------------------------------------------------------------

sampled_studies[1, ] |> glimpse()
spot_check_study(1, plot_findings = "significant")

# Spot check 02 ----------------------------------------------------------------------

sampled_studies[2, ] |> glimpse()
spot_check_study(2, plot_findings = "significant")

# Spot check 03 ----------------------------------------------------------------------

sampled_studies[3, ] |> glimpse()
spot_check_study(3, "significant")

# Spot check 04 ----------------------------------------------------------------------

sampled_studies[4, ] |> glimpse()
spot_check_study(4, "significant")

# Spot check 05 ----------------------------------------------------------------------

sampled_studies[5, ] |> glimpse()
spot_check_study(5, "significant")

# Spot check 06 ----------------------------------------------------------------------

sampled_studies[6, ] |> glimpse()
spot_check_study(6, "significant")

# Spot check 07 ----------------------------------------------------------------------

sampled_studies[7, ] |> glimpse()
spot_check_study(7, "significant")

# Spot check 08 ----------------------------------------------------------------------

sampled_studies[8, ] |> glimpse()
spot_check_study(8, "significant")

# Spot check 09 ----------------------------------------------------------------------

sampled_studies[9, ] |> glimpse()
spot_check_study(9, "significant")

# Spot check 10 ----------------------------------------------------------------------

sampled_studies[10, ] |> glimpse()
spot_check_study(10, "significant")

# Spot check 11 ----------------------------------------------------------------------

sampled_studies[11, ] |> glimpse()
spot_check_study(11, "significant")

# Spot check 12 ----------------------------------------------------------------------

# Takes too long; not worth running
sampled_studies[12, ] |> glimpse()
spot_check_study(12, "significant")

# Spot check 13 ----------------------------------------------------------------------

sampled_studies[13, ] |> glimpse()
spot_check_study(13, "significant")

# Spot check 14 ----------------------------------------------------------------------

sampled_studies[14, ] |> glimpse()
spot_check_study(14, "significant")

# Spot check 15 ----------------------------------------------------------------------

# Kind of interesting: demonstrates danger of early stopping
sampled_studies[15, ] |> glimpse()
spot_check_study(15, "significant")

# Spot check 16 ----------------------------------------------------------------------

sampled_studies[16, ] |> glimpse()
spot_check_study(16, "significant")

# Spot check 17 ----------------------------------------------------------------------

sampled_studies[17, ] |> glimpse()
spot_check_study(17, "significant")

# Spot check 18 ----------------------------------------------------------------------

# Again, demonstrates challenge with minimal evidence
sampled_studies[18, ] |> glimpse()
spot_check_study(18, "significant")

# Spot check 19 ----------------------------------------------------------------------

sampled_studies[19, ] |> glimpse()
spot_check_study(19, "significant")

# Spot check 20 ----------------------------------------------------------------------

sampled_studies[20, ] |> glimpse()
spot_check_study(20, "significant")
