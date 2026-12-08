library(dplyr)
library(here)
library(readr)

raw_path <- here(
  "data-raw",
  "frederiksen_apsr_2022",
  "dataset.dta"
)
python_code <- paste0(
  "import pandas as pd, sys; ",
  "data = pd.read_stata(r'", raw_path, "', ",
  "columns=['support','candemmg','cancom','country','resp'], ",
  "convert_categoricals=False); ",
  "data.to_csv(sys.stdout, index=False)"
)
connection <- pipe(paste("python3 -c", shQuote(python_code)))

frederiksen <- read_csv(connection, show_col_types = FALSE) |>
  transmute(
    respondent_id = as.integer(resp),
    country = factor(country, levels = c("CZ", "MX", "SK", "UK", "US")),
    candidate_support = as.numeric(support),
    undemocratic = as.numeric(candemmg),
    competence = as.integer(cancom)
  ) |>
  filter(if_all(everything(), ~ !is.na(.x)))

usethis::use_data(frederiksen, overwrite = TRUE)
