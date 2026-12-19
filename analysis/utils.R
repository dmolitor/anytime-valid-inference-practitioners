library(dplyr)
library(tidyr)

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
