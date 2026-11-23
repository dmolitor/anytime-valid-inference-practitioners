library(dplyr)
library(here)
library(readr)
library(usethis)

mutz <- read_tsv(
  here("data-raw", "mutz_apsr_2020", "trade_merged.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = CaseID,
    country = factor(country, levels = c(0, 1), labels = c("Canada", "United States")),
    trade_preference = tradeprefindex,
    extent = factor(Extent),
    ethnocentric_valuation = factor(EthnoVal, levels = c(0, 1)),
    moral_exclusion = factor(MorExcl, levels = c(0, 1)),
    trade_support = tradesup
  )

use_data(mutz, overwrite = TRUE)
