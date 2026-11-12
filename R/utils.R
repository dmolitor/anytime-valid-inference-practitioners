# Reanalyze data for a particular group in an anytime-valid fashion
av_reanalysis_group <- function(
  formula,
  data,
  treat_column = "treatment",
  cluster = NULL,
  weights = NULL,
  vcov_estimator = NULL,
  alpha = 0.05,
  alternative = c("two.sided", "less", "greater"),
  eval_n = 5
) {
  alternative <- match.arg(alternative)
  cs_alpha <- if (alternative == "two.sided") alpha else 2 * alpha
  if (cs_alpha >= 1) stop("`alpha` must be less than 0.5 for a one-sided test.")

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
    alpha = cs_alpha
  )
  # Perform sequential inference
  results_seq <- lapply(
    eval_seq,
    function(index) {
      data_i <- data |> slice_n(n = index, cluster = cluster)
      model_args <- list(formula = formula, data = data_i)
      if (!is.null(weights)) model_args$weights <- data_i[[weights]]
      model_i <- do.call(stats::lm, model_args)
      # Anytime-valid inference
      av_model <- if (is.null(cluster)) {
        avlm::av(model_i, g = g_optimal, vcov_estimator = vcov_estimator)
      } else {
        avlm::av(model_i, g = g_optimal, cluster = stats::as.formula(paste("~", cluster)))
      }
      av_estimate <- suppressWarnings({
        av_model |>
        broom::tidy(conf.int = TRUE, conf.level = 1 - cs_alpha) |>
        dplyr::mutate(
          "n" = index,
          "stat_sig" = dplyr::case_when(
            alternative == "two.sided" ~ conf.low > 0 | conf.high < 0,
            alternative == "less" ~ conf.high < 0,
            alternative == "greater" ~ conf.low > 0
          ),
          "index" = clusters[[index]]
        ) |>
        dplyr::filter(term %in% treat_column)
      })

      return(av_estimate)
    }
  )

  dplyr::bind_rows(results_seq)
}

# Reanalyze data (potentially for multiple groups) in an anytime-valid manner
# Returns results as a class that makes for easy plotting.
av_reanalyze <- function(
  formula,
  data,
  treat_column = "treatment",
  group = NULL,
  cluster = NULL,
  weights = NULL,
  vcov_estimator = NULL,
  alpha = 0.05,
  alternative = c("two.sided", "less", "greater"),
  eval_n = 5
) {
  alternative <- match.arg(alternative)

  if (is.null(group)) {
    results <- av_reanalysis_group(
      formula = formula,
      data = data,
      treat_column = treat_column,
      cluster = cluster,
      weights = weights,
      vcov_estimator = vcov_estimator,
      alpha = alpha,
      alternative = alternative,
      eval_n = eval_n
    )
  } else {
    groups <- unique(data[[group]])
    group_results <- lapply(
      groups,
      function(g) {
        data_group <- data[data[[group]] == g, ]
        group_results <- av_reanalysis_group(
          formula = formula,
          data = data_group,
          treat_column = treat_column,
          cluster = cluster,
          weights = weights,
          vcov_estimator = vcov_estimator,
          alpha = alpha,
          alternative = alternative,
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
  attr(results, "alternative") <- alternative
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

  # Calculate the first sample size when the effect is detected stat. sig.
  x <- if (!is.null(group)) dplyr::group_by(x, .data[[group]]) else x
  stat_sig_df <- x |>
    dplyr::mutate(
      first_stat_sig = ifelse(
        any(stat_sig),
        min(n[stat_sig]),
        NA
      ),
      detection_hjust = ifelse(
        first_stat_sig >= 0.6 * max(n),
        1.1,
        -0.1
      )
    ) |>
    dplyr::ungroup()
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

  p <- (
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
    p <- p + ggplot2::geom_hline(
      ggplot2::aes(yintercept = truth),
      linetype = "dotted",
      inherit.aes = TRUE
    )
  }
  p <- p +
    ggplot2::geom_text(
      ggplot2::aes(
        x = first_stat_sig,
        y = Inf,
        label = paste0("Detected at N = ", first_stat_sig),
        hjust = detection_hjust
      ),
      vjust = 3,
      size = 3,
      na.rm = TRUE
    )
  if (!is.null(group)) {
    p <- p + ggplot2::facet_wrap(
      stats::as.formula(paste("~", group)),
      nrow = 2,
      scales = "free_x"
    )
  }
  p <- p +
    ggplot2::labs(
      x = "Sample size (number of respondents)",
      y = "Estimated effect"
    ) +
    ggplot2::guides(fill = "none", color = "none") +
    ggplot2::theme_minimal() +
    ggplot2::theme(
      panel.grid.minor = ggplot2::element_blank()
    )
  
  return(p)
}

# Shuffle a vector
shuffle <- function(x) x[sample(1:length(x), length(x), replace = FALSE)]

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
