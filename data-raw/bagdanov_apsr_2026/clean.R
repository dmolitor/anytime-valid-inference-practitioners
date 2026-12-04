library(dplyr)
library(here)
library(readr)

bagdanov <- read_tsv(
  here("data-raw", "bagdanov_apsr_2026", "exp_replicate.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = SbjNum,
    legitimacy = as.numeric(Q29a_sum),
    attribute = relevel(
      factor(Attribute_1),
      ref = "Attends the local Clalit clinic when in need of medical care"
    ),
    name = factor(Name_1),
    age = factor(Age_1),
    occupation = factor(Occupation_1),
    neighborhood = factor(Neighborhood_1)
  )

usethis::use_data(bagdanov, overwrite = TRUE)
