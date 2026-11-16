library(dplyr)
library(here)

load(here("data-raw", "martin_apsr_2026", "vendor_end.RData"))

martin <- vendor_end |>
  transmute(
    respondent_id = resp_id,
    market = factor(market),
    enumerator = factor(enum),
    block = factor(block_id),
    bottom_up = as.integer(BU),
    top_down = as.integer(TD),
    combined = as.integer(Both),
    recent_receipt = as.numeric(recent_receipt_7)
  ) |>
  filter(if_all(everything(), ~ !is.na(.x)))

usethis::use_data(martin, overwrite = TRUE)
