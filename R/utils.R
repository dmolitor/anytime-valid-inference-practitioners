suppressPackageStartupMessages({
  library(avlm)
  library(broom)
  library(dplyr)
})

# Reanalyze data for a particular group in an anytime-valid fashion
av_reanalysis_group <- function(formula, data, cluster = NULL, alpha = 0.05, eval_n = 5) {
  if (is.null(cluster)) {
    clusters <- 1:nrow(data)
    eval_seq <- unique(c(seq(eval_n, nrow(data), by = eval_n), nrow(data)))
  } else {
    clusters <- unique(data[[cluster]])
    eval_seq <- unique(c(seq(eval_n, length(clusters), by = eval_n), length(clusters)))
  }
  # Determine the optimal tuning parameter g _AHEAD_ of analysis
  g_optimal <- avlm::optimal_g(
    n = last(eval_seq),
    number_of_coefficients = ncol(stats::model.matrix(formula, data)),
    alpha = alpha
  )
  # Perform sequential inference
  results_seq <- lapply(
    eval_seq,
    function(index) {
      data_i <- data |> slice_n(n = index, cluster = cluster)
      model_i <- do.call(stats::lm, list(formula = formula, data = data_i))
      # Anytime-valid inference
      av_model <- if (is.null(cluster)) {
        avlm::av(model_i, g = g_optimal)
      } else {
        avlm::av(model_i, g = g_optimal, cluster = stats::as.formula(paste("~", cluster)))
      }
      av_estimate <- suppressWarnings({
        av_model |>
        broom::tidy(conf.int = TRUE) |> 
        dplyr::mutate(
          "n" = index,
          "stat_sig" = conf.low > 0 | conf.high < 0,
          "index" = clusters[[index]]
        ) |>
        dplyr::filter(term == "treatment")
      })

      return(av_estimate)
    }
  )

  dplyr::bind_rows(results_seq)
}

# Reanalyze data (potentially for multiple groups) in an anytime-valid manner
# Returns results as a class that makes for easy plotting.
av_reanalyze <- function(formula, data, group = NULL, cluster = NULL, alpha = 0.05, eval_n = 5) {
  if (is.null(group)) {
    results <- av_reanalysis_group(formula, data, cluster, alpha, eval_n)
  } else {
    groups <- unique(data[[group]])
    group_results <- lapply(
      groups,
      function(g) {
        data_group <- data[data[[group]] == g, ]
        group_results <- av_reanalysis_group(
          formula = formula,
          data = data_group,
          cluster = cluster,
          alpha = alpha,
          eval_n = eval_n
        )
        group_results <- dplyr::mutate(group_results, {{group}} := g)
        return(group_results)
      }
    )
    results <- dplyr::bind_rows(group_results)
  }
  # Append a custom class and corresponding attributes
  class(results) <- c("avresults", class(results))
  attr(results, "group") <- group
  attr(results, "cluster") <- cluster
  attr(results, "alpha") <- alpha
  return(results)
}

# Select the last item from a list (or vector)
last <- function(x) x[[length(x)]]

#' Plot method for class avresults
#' @param x A dataframe output from the av_reanalyze function.
#' @param ... Additional arguments. In particular `y` and `by`
#'   allow the user to pass in a dataframe of ground-truth estimand
#'   values, and the joining column name, respectively.
#' @export
plot.avresults <- function(x, ...) {
  args <- list(...)
  y <- args$y
  by <- args$by

  # Extract attributes
  group <- attr(x, "group")
  cluster <- attr(x, "cluster")
  alpha <- attr(x, "alpha")

  # Calculate the sample size when the effect is detected stat. sig.
  x <- if (!is.null(group)) dplyr::group_by(x, .data[[group]]) else x
  stat_sig_df <- x |>
    dplyr::mutate(
      stat_sig_remaining = rev(
        dplyr::cumall(rev(dplyr::coalesce(stat_sig, FALSE)))
      ),
      first_stat_sig = ifelse(
        any(stat_sig_remaining),
        min(n[stat_sig_remaining]),
        NA
      )
    ) |>
    dplyr::ungroup() |>
    dplyr::select(-stat_sig_remaining)
  # Merge on true estimates (if provided)
  if (!is.null(y)) stat_sig_df <- stat_sig_df |> dplyr::left_join(y, by = by)
  
  # Generate plot
  plot_mapping <- if (is.null(group)) {
    ggplot2::aes(
      x = n,
      y = estimate,
      ymin = conf.low,
      ymax = conf.high
    )
  } else {
    ggplot2::aes(
      x = n,
      y = estimate,
      ymin = conf.low,
      ymax = conf.high,
      color = .data[[group]],
      fill = .data[[group]]
    )
  }

  guess_itt_plot <- (
    ggplot2::ggplot(stat_sig_df, plot_mapping) +
    ggplot2::geom_line(linewidth = 0.5) +
    ggplot2::geom_ribbon(alpha = 0.3, color = NA) +
    ggplot2::geom_vline(
      ggplot2::aes(xintercept = first_stat_sig),
      linetype = "dashed",
      inherit.aes = TRUE
    )
  )
  if (!is.null(y)) {
    guess_itt_plot <- guess_itt_plot + ggplot2::geom_hline(
      ggplot2::aes(yintercept = truth),
      linetype = "dotted",
      inherit.aes = TRUE
    )
  }
  guess_itt_plot <- guess_itt_plot +
    ggplot2::geom_text(
      ggplot2::aes(
        x = first_stat_sig,
        y = 0.2,
        label = paste0("Detected at N = ", first_stat_sig)
      ),
      hjust = -0.1,
      size = 3,
      na.rm = TRUE
    )
  if (!is.null(group)) {
    guess_itt_plot <- guess_itt_plot + ggplot2::facet_wrap(
      stats::as.formula(paste("~", group)),
      nrow = 2,
      scales = "free_x"
    )
  }
  guess_itt_plot <- guess_itt_plot +
    ggplot2::labs(
      x = "Sample size (number of respondents)",
      y = "Estimated effect"
    ) +
    ggplot2::guides(fill = "none", color = "none") +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank()
    )
  
  return(guess_itt_plot)
}

# Slice the top N rows or cluster groups from a df
slice_n <- function(data, n, cluster = NULL) {
  if (is.null(cluster)) {
    data |> dplyr::slice_head(n = n)
  } else {
    data |>
      dplyr::filter(
        match(.data[[cluster]], unique(.data[[cluster]])) <= n
      )
  }
}