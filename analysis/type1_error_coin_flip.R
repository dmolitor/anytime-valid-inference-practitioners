library(dplyr)
library(future.apply)
library(ggplot2)
library(here)
library(progressr)
library(scales)
library(tidyr)

set.seed(714625)

# Generate data from a DGP with a specified true probability
dgp <- function(p = 0.5, n = 1000) {
  W <- rbinom(n = n, size = 1, prob = p)
  return(W)
}

# Function to sequentially test the alternative against the null
# Does it both correctly (anytime-valid) and incorrectly (conventional)
sequential_test <- function(p = 0.5, n = 1000, burn_in = 1) {
  
  # Generate data and construct likelihood ratios and e-process
  data <- tibble(y = dgp(p = p, n = n)) |>
    mutate(
      i = row_number(),
      ## Construct e-process
      # Calculate MLE on prior data and make sure it's bounded within (0, 1)
      pi_hat = pmin(pmax(lag(cummean(y)), 0.01), 0.99),
      pi_hat = case_when(is.na(pi_hat) ~ 0.6, TRUE ~ pi_hat), # Initial value when sample size = 0
      e_value_numerator = pi_hat^y * (1 - pi_hat)^(1 - y),
      e_value_denominator = 0.5^y * (1 - 0.5)^(1-y),
      e_value = e_value_numerator / e_value_denominator,
      e_process = cumprod(e_value),
      ## Construct conventional likelihood ratio test statistic
      # Calculate MLE on all data and make sure it's bounded within (0, 1)
      pi_hat_conventional = cummean(y),
      # Construct the likelihood ratio test statistic using MLE at each sample size
      lr_numerator = (
        pi_hat_conventional^cumsum(y) *
        (1 - pi_hat_conventional)^(i - cumsum(y))
      ),
      lr_denominator = 0.5^cumsum(y) * (1 - 0.5)^(i - cumsum(y)),
      lr = lr_numerator / lr_denominator
    )
  
  # Sequentially test for rejection of the null
  data <- data |>
    mutate(
      "av" = i >= burn_in & e_process >= 1 / 0.05,
      "conventional" = i >= burn_in & lr >= exp(qchisq(0.95, df = 1)/2)
    ) |>
    pivot_longer(
      cols = c("av", "conventional"),
      names_to = "which",
      values_to = "stat_sig"
    ) |>
    rename(n = i) |>
    select(n, which, stat_sig)

  return(data)
}

# Monte carlo estimate of power for a fixed probability
power <- function(p = 0.5, mc = 1000, n = 1000, burn_in = 1) {
  mc_results <- lapply(
    1:mc,
    function(i) {
      result <- sequential_test(p = p, n = n, burn_in = burn_in)
      # Did either method reject the null?
      result_summary <- bind_rows(
        result |>
          filter(which == "av") |>
          summarize(which = first(which), stat_sig = any(stat_sig, na.rm = TRUE)),
        result |>
          filter(which == "conventional") |>
          slice_tail(n = 1) |>
          select(-n)
      )
      # Append the true probability for aggregation later
      result_summary <- result_summary |> mutate(p = p)
      return(result_summary)
    }
  )
  mc_results <- bind_rows(mc_results)
  mc_results |>
    summarize(
      method = first(which),
      p = first(p),
      power = mean(stat_sig),
      power_se = sd(stat_sig)/sqrt(n()),
      .by = which
    ) |>
    select(-which)
}

## Type 1 error simulations -----------------------------------------------------------

# Run 1000 monte carlo sims

type1_seq <- 1:1000

with_progress({
  # Create progress bar
  pb <- progressor(along = type1_seq)

  type1_error_results <- future_lapply(
    type1_seq,
    function(i) {
      result <- sequential_test(p = 0.5, n = 1000)
      # Print progress
      pb()
      return( mutate(result, i = i) )
    },
    future.seed = TRUE
  )

})

# Calculate Type 1 error for both conventional (bad) and anytime-valid (good)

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

# Plot cumulative Type 1 error rates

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
  geom_text(
    aes(
      x = 0,
      y = 0.05,
      label = "Target Type I error rate: 5%",
      vjust = -0.7,
      hjust = -0.5
    ),
    size = 3.5,
    color = "black"
  ) +
  labs(
    x = "Sample size",
    y = "Cumulative Type I error rate",
    color = "Reject null if\nlikelihood ratio"
  ) +
  # scale_x_continuous(trans = log10_trans()) +
  scale_y_continuous(labels = label_percent(), breaks = c(0, 0.2, 0.4, 0.6)) +
  scale_fill_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607")
  ) +
  scale_color_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607"),
    breaks = c("conventional", "av"),
    labels = c("av" = "ever exceeds 20", "conventional" = "ever exceeds 6.83")
  ) +
  guides(fill = "none") +
  theme_minimal() +
  theme(
    panel.grid.minor.x = element_blank(),
    panel.grid.minor.y = element_blank()
  )
)

ggsave(
  here("figures", "type1_error_sim_coin_flip.png"),
  plot = type1_error_plot,
  height = 3,
  width = 6,
  dpi = 500
)

## Power simulations -----------------------------------------------------------

n_mc_sim <- 1000
p_grid <- seq(0.38, 0.62, by = 0.005)

plan(multisession)
with_progress({

  # Create progress bar
  pb <- progressor(along = p_grid)

  # Run power simulations
  power_df_list <- future_lapply(
    p_grid,
    function(p) {
      results <- power(p = p, mc = n_mc_sim, n = 1000)
      pb()
      return(results)
    },
    future.seed = TRUE
  )

})
power_df <- bind_rows(power_df_list)
plan(sequential)

# Plot power curves

power_df_plot <- power_df |>
  mutate(
    power_lower = power - qnorm(1 - 0.05/2)*power_se,
    power_upper = power + qnorm(1 - 0.05/2)*power_se
  )
power_plot <- (
  ggplot(
    power_df_plot |> filter(p < 0.5),
    aes(
      x = p,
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
  geom_line(
    data = power_df_plot |> filter(p > 0.5),
    mapping = aes(
      x = p,
      y = power,
      color = method,
      group = method
    ),
    inherit.aes = FALSE
  ) +
  geom_ribbon(
    data = power_df_plot |> filter(p > 0.5),
    mapping = aes(
      x = p,
      y = power,
      ymin = power_lower,
      ymax = power_upper,
      color = method,
      fill = method,
      group = method
    ),
    alpha = 0.2,
    color = NA,
    inherit.aes = FALSE,
  ) +
  # geom_hline(yintercept = 0.05, linetype = "dashed") +
  labs(x = expression(pi), y = "Power", color = "", group = "") +
  scale_y_continuous(
    labels = label_percent(),
    breaks = c(0, 0.05, 0.25, 0.5, 0.75, 1)
  ) +
  scale_fill_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607")
  ) +
  scale_color_manual(
    values = c("av" = "#3a86ff", "conventional" = "#fb5607"),
    labels = c("av" = "Anytime-valid", "conventional" = "Conventional")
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
  here("figures", "power_coin_flip.png"),
  plot = power_plot,
  height = 3.5,
  width = 4.5,
  dpi = 500
)
