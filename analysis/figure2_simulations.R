suppressPackageStartupMessages({
  library(dplyr)
  library(future.apply)
  library(here)
  library(readr)
})

set.seed(972548)
source(here("analysis", "utils.R"))

## Power simulations -----------------------------------------------------------

n_mc_sim <- 1000
p_grid <- seq(0.38, 0.62, by = 0.001)

# Run power simulations in parallel
plan(multisession)
power_df_list <- future_lapply(
  p_grid,
  function(p) {
    power(p = p, mc = n_mc_sim, n = 1000)
  },
  future.seed = TRUE
)
power_df <- bind_rows(power_df_list)
plan(sequential)

write_csv(power_df, here("tables", "figure2.csv"))