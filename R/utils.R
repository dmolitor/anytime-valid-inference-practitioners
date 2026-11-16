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
    horizon <- nrow(data)
  } else {
    clusters <- unique(data[[cluster]])
    horizon <- length(clusters)
  }
  if (horizon < 1) stop("`data` must contain at least one observation or cluster.")
  if (eval_n < 1) stop("`eval_n` must be a positive integer.")

  first_eval <- min(eval_n, horizon)
  eval_seq <- unique(c(seq(first_eval, horizon, by = eval_n), horizon))

  # A small prefix can contain only one observed level of a factor, in which
  # case stats::lm() cannot yet construct the requested model matrix. Start at
  # the first scheduled look for which the formula is defined. Because samples
  # are nested, all later looks retain those observed levels.
  model_is_defined <- vapply(
    eval_seq,
    function(index) {
      data_i <- data |> slice_n(n = index, cluster = cluster)
      tryCatch(
        {
          model_frame_i <- stats::model.frame(
            formula,
            data_i,
            drop.unused.levels = TRUE
          )
          stats::model.matrix(formula, model_frame_i)
          TRUE
        },
        error = function(e) FALSE
      )
    },
    logical(1)
  )
  eval_seq <- eval_seq[model_is_defined]
  if (length(eval_seq) == 0) {
    stop("The regression formula is not defined for any scheduled sample size.")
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

# Run one fixed-sample and anytime-valid specification and return one row per
# requested finding. This is an internal helper used by the analysis scripts.
analyze_spec <- function(
  data,
  formula,
  terms,
  finding_labels,
  study,
  cluster = NULL,
  weights = NULL,
  alpha = 0.05,
  alternative = "two.sided",
  eval_n = 100
) {
  if (length(terms) != length(finding_labels)) {
    stop("`terms` and `finding_labels` must have the same length.")
  }
  if (!alternative %in% c("two.sided", "less", "greater")) {
    stop("`alternative` must be 'two.sided', 'less', or 'greater'.")
  }

  needed <- unique(c(all.vars(formula), cluster, weights))
  missing_variables <- setdiff(needed, names(data))
  if (length(missing_variables) > 0) {
    stop("Missing analysis variables: ", paste(missing_variables, collapse = ", "))
  }
  data <- data |>
    dplyr::filter(dplyr::if_all(dplyr::all_of(needed), ~ !is.na(.x)))
  if (nrow(data) == 0) stop("No complete observations remain for this model.")

  # None of the APSR 2026 archives supplies a respondent recruitment timestamp.
  # Use the script's fixed seed to create a reproducible random arrival order,
  # preserving respondent clusters when applicable.
  if (is.null(cluster)) {
    data <- data[sample(seq_len(nrow(data))), , drop = FALSE]
  } else {
    cluster_order <- sample(unique(data[[cluster]]))
    data <- data |>
      dplyr::arrange(match(.data[[cluster]], cluster_order))
  }

  model_terms <- colnames(stats::model.matrix(formula, data))
  missing_terms <- setdiff(terms, model_terms)
  if (length(missing_terms) > 0) {
    stop("Requested coefficient(s) not in model: ", paste(missing_terms, collapse = ", "))
  }

  # Used only by the lightweight repository readiness check. It validates the
  # data, formula, target terms, labels, and cluster/weight variables without
  # fitting either the fixed-sample or anytime-valid model.
  if (isTRUE(getOption("avdata.validate_only", FALSE))) {
    return(dplyr::tibble(
      study = study,
      finding = finding_labels,
      fixed_estimate = NA_real_,
      fixed_rejected = NA,
      av_final_estimate = NA_real_,
      av_rejected = NA,
      first_rejection_n = NA_integer_,
      full_n = if (is.null(cluster)) {
        nrow(data)
      } else {
        dplyr::n_distinct(data[[cluster]])
      }
    ))
  }

  fixed_args <- list(
    fml = formula,
    data = data,
    vcov = if (is.null(cluster)) {
      "hetero"
    } else {
      stats::as.formula(paste("~", cluster))
    }
  )
  if (!is.null(weights)) fixed_args$weights <- data[[weights]]
  fixed_model <- do.call(fixest::feols, fixed_args)

  fixed <- broom::tidy(fixed_model) |>
    dplyr::filter(term %in% terms) |>
    dplyr::mutate(
      finding = dplyr::recode(term, !!!stats::setNames(finding_labels, terms)),
      fixed_rejected = dplyr::case_when(
        alternative == "two.sided" ~ p.value < alpha,
        alternative == "less" & estimate < 0 ~ p.value / 2 < alpha,
        alternative == "less" ~ 1 - p.value / 2 < alpha,
        alternative == "greater" & estimate > 0 ~ p.value / 2 < alpha,
        TRUE ~ 1 - p.value / 2 < alpha
      )
    ) |>
    dplyr::transmute(term, finding, fixed_estimate = estimate, fixed_rejected)

  av <- av_reanalyze(
    formula = formula,
    data = data,
    treat_column = terms,
    cluster = cluster,
    weights = weights,
    vcov_estimator = if (is.null(cluster)) "HC1" else NULL,
    alpha = alpha,
    alternative = alternative,
    eval_n = eval_n
  )

  av |>
    dplyr::group_by(term) |>
    dplyr::summarize(
      av_final_estimate = estimate[which.max(n)],
      av_rejected = any(stat_sig %in% TRUE),
      first_rejection_n = if (any(stat_sig %in% TRUE)) {
        min(n[stat_sig %in% TRUE])
      } else {
        NA_integer_
      },
      full_n = max(n),
      .groups = "drop"
    ) |>
    dplyr::left_join(fixed, by = "term", relationship = "one-to-one") |>
    dplyr::transmute(
      study,
      finding,
      fixed_estimate,
      fixed_rejected,
      av_final_estimate,
      av_rejected,
      first_rejection_n,
      full_n
    )
}
