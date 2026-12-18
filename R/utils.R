# Reanalyze data for a particular group in an anytime-valid fashion
av_reanalysis_group <- function(
  formula,
  data,
  treat_column = "treatment",
  cluster = NULL,
  order_cluster = cluster,
  weights = NULL,
  vcov_estimator = NULL,
  alpha = 0.05,
  alternative = c("two.sided", "less", "greater"),
  burn_in = NULL,
  g_n = NULL,
  eval_n = 5
) {
  alternative <- match.arg(alternative)
  cs_alpha <- if (alternative == "two.sided") alpha else 2 * alpha
  if (cs_alpha >= 1) stop("`alpha` must be less than 0.5 for a one-sided test.")

  if (is.null(order_cluster)) {
    clusters <- 1:nrow(data)
    horizon <- nrow(data)
  } else {
    clusters <- unique(data[[order_cluster]])
    horizon <- length(clusters)
  }
  if (horizon < 1) stop("`data` must contain at least one observation or cluster.")
  if (eval_n < 1) stop("`eval_n` must be a positive integer.")

  if (is.null(burn_in)) burn_in <- if (is.null(order_cluster)) 100 else 50
  first_eval <- min(burn_in, horizon)
  eval_seq <- unique(c(seq(first_eval, horizon, by = eval_n), horizon))

  # Determine the optimal tuning parameter g _AHEAD_ of analysis
  g_args <- list(
    n = if (is.null(g_n)) last(eval_seq) else g_n,
    number_of_coefficients = ncol(stats::model.matrix(formula, data)),
    alpha = cs_alpha
  )
  # For cluster-robust inference, avlm defines the denominator degrees of
  # freedom as the number of clusters minus one, rather than the number of
  # clusters minus the number of regression coefficients.
  if (!is.null(cluster)) g_args$nu <- last(eval_seq) - 1
  g_optimal <- do.call(avlm::optimal_g, g_args)

  # Before a regression and its covariance matrix are estimable, the valid
  # confidence set is the whole real line. Retaining these scheduled looks is
  # especially important when eval_n = 1: early prefixes commonly lack factor
  # levels, residual degrees of freedom, clusters, or outcome variation.
  unavailable_look <- function(index, error) {
    dplyr::tibble(
      term = treat_column,
      estimate = NA_real_,
      std.error = Inf,
      statistic = NA_real_,
      p.value = 1,
      e.value = NA_real_,
      conf.low = -Inf,
      conf.high = Inf,
      n = index,
      stat_sig = FALSE,
      index = rep(clusters[[index]], length(treat_column)),
      .available = FALSE,
      .error = conditionMessage(error)
    )
  }

  # Perform sequential inference
  results_seq <- lapply(
    eval_seq,
    function(index) {
      tryCatch(
        suppressWarnings({
          data_i <- data |> slice_n(n = index, cluster = order_cluster)
          model_args <- list(formula = formula, data = data_i)
          if (!is.null(weights)) model_args$weights <- data_i[[weights]]
          model_i <- do.call(stats::lm, model_args)

          # Anytime-valid inference
          av_model <- if (is.null(cluster)) {
            avlm::av(model_i, g = g_optimal, vcov_estimator = vcov_estimator)
          } else {
            avlm::av(
              model_i,
              g = g_optimal,
              cluster = stats::as.formula(paste("~", cluster))
            )
          }

          av_info <- utils::getFromNamespace("av_vcov", "avlm")(av_model)
          av_t <- av_info$coefficients / sqrt(diag(av_info$vcov))
          av_e_values <- exp(
            utils::getFromNamespace("log_G_t", "avlm")(
              t2 = av_t^2,
              nu = av_info$nu,
              n = av_info$n,
              g = g_optimal
            )
          )

          av_estimate <- av_model |>
            broom::tidy(conf.int = TRUE, conf.level = 1 - cs_alpha) |>
            dplyr::mutate(
              "e.value" = unname(av_e_values[term]),
              "n" = index,
              "stat_sig" = dplyr::case_when(
                alternative == "two.sided" ~ conf.low > 0 | conf.high < 0,
                alternative == "less" ~ conf.high < 0,
                alternative == "greater" ~ conf.low > 0
              ),
              "index" = clusters[[index]],
              ".available" = TRUE,
              ".error" = NA_character_
            ) |>
            dplyr::filter(term %in% treat_column)

          if (
            nrow(av_estimate) != length(treat_column) ||
            !setequal(av_estimate$term, treat_column)
          ) {
            stop("One or more requested coefficients are unavailable.")
          }

          av_estimate
        }),
        error = function(e) unavailable_look(index, e)
      )
    }
  )

  results <- dplyr::bind_rows(results_seq)
  final_results <- results |>
    dplyr::filter(n == horizon)
  if (
    nrow(final_results) != length(treat_column) ||
    !all(final_results$.available)
  ) {
    final_error <- paste(unique(final_results$.error), collapse = "; ")
    stop(
      "The full-sample anytime-valid model could not be estimated: ",
      final_error
    )
  }

  results |>
    dplyr::select(-.available, -.error)
}

# Reanalyze data (potentially for multiple groups) in an anytime-valid manner
# Returns results as a class that makes for easy plotting.
av_reanalyze <- function(
  formula,
  data,
  treat_column = "treatment",
  group = NULL,
  cluster = NULL,
  order_cluster = cluster,
  weights = NULL,
  vcov_estimator = NULL,
  alpha = 0.05,
  alternative = c("two.sided", "less", "greater"),
  burn_in = NULL,
  g_n = NULL,
  eval_n = 5
) {
  alternative <- match.arg(alternative)
  if (is.null(burn_in)) burn_in <- if (is.null(order_cluster)) 100 else 50

  if (is.null(group)) {
    results <- av_reanalysis_group(
      formula = formula,
      data = data,
      treat_column = treat_column,
      cluster = cluster,
      order_cluster = order_cluster,
      weights = weights,
      vcov_estimator = vcov_estimator,
      alpha = alpha,
      alternative = alternative,
      burn_in = burn_in,
      g_n = g_n,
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
          order_cluster = order_cluster,
          weights = weights,
          vcov_estimator = vcov_estimator,
          alpha = alpha,
          alternative = alternative,
          burn_in = burn_in,
          g_n = g_n,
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
  attr(results, "order_cluster") <- order_cluster
  attr(results, "alpha") <- alpha
  attr(results, "alternative") <- alternative
  attr(results, "burn_in") <- burn_in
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
        any(stat_sig, na.rm = TRUE),
        min(n[stat_sig %in% TRUE]),
        NA
      ),
      full_n = max(n),
      detection_hjust = ifelse(
        first_stat_sig >= 0.6 * max(n),
        1.1,
        -0.1
      )
    ) |>
    dplyr::ungroup() |>
    dplyr::filter(is.finite(conf.low), is.finite(conf.high))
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
        label = paste0(
          "Detected at N = ", first_stat_sig, " / ", full_n,
          " (", round(100 * first_stat_sig / full_n), "%)"
        ),
        hjust = detection_hjust
      ),
      vjust = 3,
      size = 3,
      na.rm = TRUE
    )
  if (!is.null(group)) {
    p <- p + ggplot2::facet_wrap(
      stats::as.formula(paste("~", group)),
      ncol = 2,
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
  order_cluster = cluster,
  weights = NULL,
  vcov_estimator = "HC1",
  alpha = 0.05,
  counterfactual_alphas = NULL,
  alternative = "two.sided",
  burn_in = NULL,
  g_n = NULL,
  eval_n = 100
) {
  counterfactual_alphas <- unique(counterfactual_alphas)
  counterfactual_alpha_labels <- vapply(
    counterfactual_alphas,
    function(value) format(value, scientific = FALSE, trim = TRUE),
    character(1)
  )
  counterfactual_column_names <- unlist(lapply(
    counterfactual_alpha_labels,
    function(label) c(
      paste0("fixed_rejected_", label),
      paste0("av_rejected_", label),
      paste0("first_rejection_n_", label),
      paste0("first_rejection_estimate_", label),
      paste0("sample_saved_", label)
    )
  ), use.names = FALSE)

  needed <- unique(c(all.vars(formula), cluster, order_cluster, weights))
  data <- data |>
    dplyr::filter(dplyr::if_all(dplyr::all_of(needed), ~ !is.na(.x)))

  # Most APSR replication archives do not supply a respondent recruitment timestamp.
  # Use the script's fixed seed to create a reproducible random arrival order,
  # preserving respondent clusters when applicable.
  if (is.null(order_cluster)) {
    data <- data[sample(seq_len(nrow(data))), , drop = FALSE]
  } else {
    cluster_order <- sample(unique(data[[order_cluster]]))
    data <- data |>
      dplyr::arrange(match(.data[[order_cluster]], cluster_order))
  }

  fixed_args <- list(
    fml = formula,
    data = data,
    vcov = if (is.null(cluster)) {
      if (identical(vcov_estimator, "HC0")) {
        "iid"
      } else if (is.null(vcov_estimator)) {
        "iid"
      } else {
        vcov_estimator
      }
    } else {
      stats::as.formula(paste("~", cluster))
    }
  )
  if (!is.null(weights)) fixed_args$weights <- data[[weights]]
  fixed_model <- do.call(fixest::feols, fixed_args)
  if (is.null(cluster) && identical(vcov_estimator, "HC0")) {
    fixed_model <- summary(
      fixed_model,
      vcov = sandwich::vcovHC(fixed_model, type = "HC0")
    )
  }

  fixed <- broom::tidy(
    fixed_model,
    conf.int = TRUE,
    conf.level = 1 - alpha
  ) |>
    dplyr::filter(term %in% terms) |>
    dplyr::mutate(
      finding = dplyr::recode(term, !!!stats::setNames(finding_labels, terms)),
      fixed_raw_p_value = p.value,
      fixed_p_value = dplyr::case_when(
        alternative == "two.sided" ~ p.value,
        alternative == "less" & estimate < 0 ~ p.value / 2,
        alternative == "less" ~ 1 - p.value / 2,
        alternative == "greater" & estimate > 0 ~ p.value / 2,
        TRUE ~ 1 - p.value / 2
      ),
      fixed_rejected = fixed_p_value < alpha
    ) |>
    dplyr::transmute(
      term,
      finding,
      fixed_estimate = estimate,
      fixed_std_error = std.error,
      fixed_raw_p_value,
      fixed_p_value,
      fixed_conf_low = conf.low,
      fixed_conf_high = conf.high,
      fixed_rejected
    )

  for (i in seq_along(counterfactual_alphas)) {
    fixed[[paste0("fixed_rejected_", counterfactual_alpha_labels[[i]])]] <-
      fixed$fixed_p_value < counterfactual_alphas[[i]]
  }

  av <- av_reanalyze(
    formula = formula,
    data = data,
    treat_column = terms,
    cluster = cluster,
    order_cluster = order_cluster,
    weights = weights,
    vcov_estimator = if (is.null(cluster)) vcov_estimator else NULL,
    alpha = alpha,
    alternative = alternative,
    burn_in = burn_in,
    g_n = g_n,
    eval_n = eval_n
  )

  av <- av |>
    dplyr::mutate(
      .decision_p_value = dplyr::case_when(
        is.na(estimate) ~ 1,
        alternative == "two.sided" ~ p.value,
        alternative == "less" & estimate < 0 ~ p.value / 2,
        alternative == "less" ~ 1 - p.value / 2,
        alternative == "greater" & estimate > 0 ~ p.value / 2,
        TRUE ~ 1 - p.value / 2
      )
    )

  av_collector <- getOption("avdata.av_collector")
  if (!is.null(av_collector)) {
    collector_key <- getOption("avdata.av_collector_key")
    av_collector[[collector_key]] <- dplyr::bind_rows(
      av_collector[[collector_key]],
      av |>
        dplyr::mutate(
          index = as.character(index),
          study = .env$study,
          finding = dplyr::recode(
            term,
            !!!stats::setNames(finding_labels, terms)
          ),
          .before = 1
        )
    )
  }

  av_summary <- av |>
    dplyr::group_by(term) |>
    dplyr::summarize(
      av_final_estimate = estimate[which.max(n)],
      av_final_p_value = p.value[which.max(n)],
      av_final_decision_p_value = .decision_p_value[which.max(n)],
      av_final_e_value = e.value[which.max(n)],
      av_min_p_value = if (any(is.finite(.decision_p_value))) {
        min(.decision_p_value[is.finite(.decision_p_value)])
      } else {
        NA_real_
      },
      av_rejected = any(.decision_p_value < alpha, na.rm = TRUE),
      first_rejection_n = if (any(.decision_p_value < alpha, na.rm = TRUE)) {
        min(n[.decision_p_value < alpha], na.rm = TRUE)
      } else {
        NA_integer_
      },
      full_n = max(n),
      .groups = "drop"
    )

  for (i in seq_along(counterfactual_alphas)) {
    counterfactual_alpha <- counterfactual_alphas[[i]]
    label <- counterfactual_alpha_labels[[i]]
    rejected_name <- paste0("av_rejected_", label)
    first_rejection_name <- paste0("first_rejection_n_", label)
    first_rejection_estimate_name <- paste0(
      "first_rejection_estimate_",
      label
    )
    sample_saved_name <- paste0("sample_saved_", label)
    counterfactual_summary <- av |>
      dplyr::group_by(term) |>
      dplyr::summarize(
        !!rejected_name := any(
          .decision_p_value < counterfactual_alpha,
          na.rm = TRUE
        ),
        !!first_rejection_name := if (
          any(.decision_p_value < counterfactual_alpha, na.rm = TRUE)
        ) {
          min(n[.decision_p_value < counterfactual_alpha], na.rm = TRUE)
        } else {
          NA_integer_
        },
        !!first_rejection_estimate_name := if (
          any(.decision_p_value < counterfactual_alpha, na.rm = TRUE)
        ) {
          estimate[
            which(
              n == min(
                n[.decision_p_value < counterfactual_alpha],
                na.rm = TRUE
              )
            )[[1]]
          ]
        } else {
          NA_real_
        },
        !!sample_saved_name := if (
          any(.decision_p_value < counterfactual_alpha, na.rm = TRUE)
        ) {
          1 - min(n[.decision_p_value < counterfactual_alpha], na.rm = TRUE) /
            max(n)
        } else {
          NA_real_
        },
        .groups = "drop"
      )
    av_summary <- dplyr::left_join(
      av_summary,
      counterfactual_summary,
      by = "term",
      relationship = "one-to-one"
    )
  }

  av_summary |>
    dplyr::left_join(fixed, by = "term", relationship = "one-to-one") |>
    dplyr::mutate(
      study = .env$study,
      alternative = .env$alternative,
      .before = 1
    ) |>
    dplyr::select(
      study,
      finding,
      alternative,
      fixed_estimate,
      fixed_std_error,
      fixed_raw_p_value,
      fixed_p_value,
      fixed_conf_low,
      fixed_conf_high,
      fixed_rejected,
      av_final_estimate,
      av_final_p_value,
      av_final_decision_p_value,
      av_final_e_value,
      av_min_p_value,
      av_rejected,
      first_rejection_n,
      full_n,
      dplyr::all_of(counterfactual_column_names)
    )
}
