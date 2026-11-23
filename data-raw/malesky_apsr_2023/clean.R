library(dplyr)
library(here)
library(readr)
library(usethis)

malesky <- read_tsv(
  here("data-raw", "malesky_apsr_2023", "VNA_RCT_working.tab"),
  show_col_types = FALSE
) |>
  transmute(
    delegate_id = factor(ID),
    spoke = as.numeric(spoke),
    citizen_electoral = as.numeric(citizen_electoral),
    citizen_upward = as.numeric(citizen_upward),
    firm_electoral = as.numeric(firm_electoral),
    firm_upward = as.numeric(firm_upward),
    full_time = as.numeric(fulltime),
    central_nominee = as.numeric(centnom),
    competitive = as.numeric(competitive),
    saturation_1 = as.numeric(t1_share),
    saturation_2 = as.numeric(t2_share),
    saturation_3 = as.numeric(t3_share),
    saturation_4 = as.numeric(t4_share)
  )

use_data(malesky, overwrite = TRUE)
