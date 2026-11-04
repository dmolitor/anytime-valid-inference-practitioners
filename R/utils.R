suppressPackageStartupMessages({
  library(avlm)
  library(broom)
  library(dplyr)
})

#' Reanalyze data for a particular group in an anytime-valid fashion
av_reanalysis_group <- function(formula, data, cluster = NULL, alpha = 0.05, eval_n = 5) {
  if (is.null(cluster)) {
    clusters <- 1:nrow(data)
    eval_seq <- unique(c(seq(eval_n, nrow(data), by = eval_n), nrow(data)))
  } else {
    clusters <- unique(data[[cluster]])
    eval_seq <- unique(c(seq(eval_n, length(clusters), by = eval_n), length(clusters)))
  }
  # Determine the optimal tuning parameter g _AHEAD_ of analysis
  g_optimal <- optimal_g(
    n = last(eval_seq),
    number_of_coefficients = ncol(model.matrix(formula, data)),
    alpha = alpha
  )
  # Perform sequential inference
  results_seq <- lapply(
    eval_seq,
    function(index) {
      data_i <- data |> slice_n(n = index, cluster = cluster)
      model_i <- do.call(lm, list(formula = formula, data = data_i))
      # model_i <- lm(formula, data = data_i)
      # Anytime-valid inference
      av_model <- if (is.null(cluster)) {
        av(model_i, g = g_optimal)
      } else {
        av(model_i, g = g_optimal, cluster = as.formula(paste("~", cluster)))
      }
      av_estimate <- suppressWarnings({
        av_model |>
        tidy(conf.int = TRUE) |> 
        mutate(
          "n" = index,
          "stat_sig" = conf.low > 0 | conf.high < 0,
          "index" = clusters[[index]]
        ) |>
        filter(term == "treatment")
      })

      return(av_estimate)
    }
  )

  bind_rows(results_seq)
}

# Reanalyze data (potentially for multiple groups) in an anytime-valid manner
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
        group_results <- mutate(group_results, {{group}} := g)
        return(group_results)
      }
    )
    results <- bind_rows(group_results)
  }
  return(results)
}

#' Slice the top N rows or cluster groups from a df
slice_n <- function(data, n, cluster = NULL) {
  if (is.null(cluster)) {
    data |> slice_head(n = n)
  } else {
    data |> filter( match(.data[[cluster]], unique(.data[[cluster]])) <= n )
  }
}

#' Select the last item from a list (or vector)
last <- function(x) x[[length(x)]]