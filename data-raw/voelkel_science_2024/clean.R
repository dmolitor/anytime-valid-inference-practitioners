library(dplyr)
library(here)
library(readr)

intervention_names <- read_csv(
  here(
    "data-raw", "voelkel_science_2024",
    "SDC - Data - Intervention Names.csv"
  ),
  show_col_types = FALSE
)

voelkel <- read_csv(
  here(
    "data-raw", "voelkel_science_2024",
    "SDC - Data - Recoded.csv"
  ),
  show_col_types = FALSE
) |>
  left_join(
    intervention_names,
    by = c("Condition" = "Intervention_Name_Data"),
    relationship = "many-to-one",
    unmatched = "error"
  ) |>
  transmute(
    completion_time = as.POSIXct(
      EndDate,
      format = "%Y-%m-%dT%H:%M:%SZ",
      tz = "UTC"
    ),
    condition = stats::relevel(
      factor(Intervention_Name_Manuscript),
      ref = "Null Control"
    ),
    partisan_animosity = as.numeric(PA) / 100,
    undemocratic_practices = as.numeric(ADA) / 100,
    partisan_violence = as.numeric(SPV) / 100,
    partisan_animosity_weight = as.numeric(weights_pa),
    undemocratic_practices_weight = as.numeric(weights_ada),
    partisan_violence_weight = as.numeric(weights_spv),
    gender = factor(Gender),
    age = as.integer(Age),
    race = factor(Race),
    education = factor(Education),
    party = factor(Inparty_Person),
    partisan_identity = as.numeric(PI_Pre),
    supplier = factor(Supplier)
  ) |>
  arrange(completion_time)

usethis::use_data(voelkel, overwrite = TRUE)
