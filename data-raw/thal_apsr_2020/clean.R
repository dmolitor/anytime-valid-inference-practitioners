library(dplyr)
library(here)
library(readr)
library(usethis)

thal <- read_tsv(
  here("data-raw", "thal_apsr_2020", "apsrtest2.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = row_number(),
    condition = factor(
      condition,
      levels = 1:5,
      labels = c(
        "Placebo", "Concrete", "Conspicuous consumption",
        "Self-esteem", "Social approval"
      )
    ),
    economic_conservatism = rowMeans(
      cbind(taxdechi, capgains, regindustry)
    )
  )

use_data(thal, overwrite = TRUE)
