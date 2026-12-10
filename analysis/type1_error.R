library(avlm)
library(broom)
library(dplyr)
library(future.apply)
library(ggplot2)
library(here)
library(progressr)
library(scales)

set.seed(861965)

#' Generate data from a DGP with a specified true ATE
dgp <- function(ate = 0, n = 1000) {
  W <- rbinom(n = n, size = 1, prob = 1/2)
  epsilon <- rnorm(n = n)
  Y <- (W * rnorm(n = n, mean = ate)) + ((1 - W) * rnorm(n = n, mean = 0)) + epsilon
  tibble(Y = Y, W = W)
}

#' Sequentially test hypothesis H_0: ATE = 0
sequential_test <- function(formula, data, alpha = 0.05, eval_n = 10) {
  eval_seq <- seq(eval_n, nrow(data), by = eval_n)
  # Determine the optimal tuning parameter g _AHEAD_ of analysis
  g_optimal <- optimal_g(
    n = nrow(data),
    number_of_coefficients = ncol(model.matrix(formula, data)),
    alpha = alpha
  )
  # Perform sequential inference
  results_seq <- lapply(
    eval_seq,
    function(index) {
      data_i <- data[1:index, ]
      model_i <- lm(formula, data_i)
      # Conventional inference
      conventional_stat_sig <- tidy(model_i, conf.int = TRUE) |> 
        mutate(stat_sig = conf.low > 0 | conf.high < 0) |>
        filter(term == "W") |>
        pull(stat_sig)
      # Anytime-valid inference
      av_stat_sig <- suppressWarnings({
        av(model_i, g = g_optimal) |>
        tidy(conf.int = TRUE) |> 
        mutate(stat_sig = conf.low > 0 | conf.high < 0) |>
        filter(term == "W") |>
        pull(stat_sig)
      })
      # Return stat. sig. result for conventional vs av inference
      tibble(
        n = index,
        which = c("Conventional", "Anytime-Valid"),
        stat_sig = c(conventional_stat_sig, av_stat_sig)
      )
    }
  )

  bind_rows(results_seq)
}

#' Monte carlo estimate of OLS t-test power for a fixed effect size
power <- function(effect, n = 1000) {
  pb <- progressor(along = 1:n)
  mc_results <- future_lapply(
    1:n,
    function(i) {
      result <- sequential_test(
        formula = Y ~ W,
        data = (d <- dgp(ate = effect, n = 1000)),
        alpha = 0.05,
        eval_n = 20
      )
      # Summarize results
      result_summary <- bind_rows(
        result |>
          filter(which == "Anytime-Valid") |>
          summarize(which = first(which), stat_sig = any(stat_sig, na.rm = TRUE)),
        result |>
          filter(which == "Conventional") |>
          slice_tail(n = 1) |>
          select(-n)
      ) 
      result_summary <- result_summary |> mutate(effect = effect)
      pb()
      return(result_summary)
    },
    future.seed = TRUE,
    future.packages = c("avlm", "broom", "dplyr", "future.apply")
  )
  mc_results <- bind_rows(mc_results)
  mc_results |>
    summarize(
      method = first(which),
      effect = first(effect),
      power = mean(stat_sig),
      power_se = sd(stat_sig)/sqrt(n()),
      .by = which
    ) |>
    select(-which)
}

## Type 1 error simulations -------------------------------

type1_seq <- 1:1000

plan(multisession)
# Wrap in with_progress to print progress!
with_progress({
  # Create progress bar
  pb <- progressor(along = type1_seq)

  type1_error_results <- future_lapply(
    type1_seq,
    function(i) {
      result <- sequential_test(
        formula = Y ~ W,
        data = dgp(n = 1000),
        alpha = 0.05,
        eval_n = 5
      )
      # Print progress
      pb()
      return( mutate(result, i = i) )
    },
    future.seed = TRUE,
    future.packages = c("avlm", "broom", "dplyr", "future.apply")
  )

})
plan(sequential)

type1_error_df <- bind_rows(type1_error_results) |>
  arrange(i, which, n) |>
  group_by(i, which) |>
  mutate(
    stat_sig = as.integer(stat_sig),
    any_stat_sig = cumsum(stat_sig) > 0
  ) |>
  ungroup() |>
  summarize(
    type1_error = mean(any_stat_sig, na.rm = TRUE),
    type1_error_se = sd(any_stat_sig, na.rm = TRUE)/sqrt(n()),
    type1_error_upper = type1_error + 1.96*type1_error_se,
    type1_error_lower = type1_error - 1.96*type1_error_se,
    .by = c(which, n)
  )

## Plot cumulative Type 1 error rates

type1_error_plot <- (
  ggplot(
    type1_error_df,
    aes(
      x = n,
      y = type1_error,
      ymin = type1_error_lower,
      ymax = type1_error_upper,
      color = which,
      fill = which,
      group = which
    )
  ) +
  geom_line() +
  geom_ribbon(alpha = 0.2, color = NA) +
  geom_hline(yintercept = 0.05, linetype = "dashed") +
  labs(x = "Sample size", y = "Cumulative Type I error rate", color = "") +
  scale_y_continuous(labels = label_percent()) +
  scale_fill_manual(
    values = c("Anytime-Valid" = "#3a86ff", "Conventional" = "#fb5607")
  ) +
  scale_color_manual(
    values = c("Anytime-Valid" = "#3a86ff", "Conventional" = "#fb5607")
  ) +
  guides(fill = "none") +
  theme_minimal() +
  theme(
    legend.position = "bottom",
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )
)

ggsave(
  here("figures", "type1_error_sim.png"),
  plot = type1_error_plot,
  height = 4,
  width = 4,
  dpi = 500
)

## Power simulations

n_mc_sim <- 1000
effect_grid <- seq(-0.6, 0.6, by = 0.05)

plan(multisession)
with_progress({

  power_df_list <- lapply(
    effect_grid,
    function(effect) {
      cat("Effect size:", effect, "\n")
      power(effect = effect, n = n_mc_sim)
    }
  )

})
power_df <- bind_rows(power_df_list)
plan(sequential)

## Plot power curves

power_df_plot <- power_df |>
  mutate(
    power_lower = power - qnorm(1 - 0.05/2)*power_se,
    power_upper = power + qnorm(1 - 0.05/2)*power_se
  )
power_plot <- (
  ggplot(
    power_df_plot,
    aes(
      x = effect,
      y = power,
      ymin = power_lower,
      ymax = power_upper,
      color = method,
      fill = method,
      group = method
    )
  ) +
  geom_line() +
  geom_ribbon(alpha = 0.2, color = NA) +
  # geom_hline(yintercept = 0.05, linetype = "dashed") +
  labs(x = "Effect size", y = "Power", color = "", group = "") +
  scale_y_continuous(
    labels = label_percent(),
    breaks = c(0, 0.05, 0.25, 0.5, 0.75, 1)
  ) +
  scale_color_manual(
    values = c("Anytime-Valid" = "#3a86ff", "Conventional" = "#fb5607")
  ) +
  scale_fill_manual(
    values = c("Anytime-Valid" = "#3a86ff", "Conventional" = "#fb5607")
  ) +
  theme_minimal() +
  guides(fill = "none") +
  theme(
    legend.position = "bottom",
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )
)

ggsave(
  here("figures", "power.png"),
  plot = power_plot,
  height = 3.5,
  width = 4.5,
  dpi = 500
)
