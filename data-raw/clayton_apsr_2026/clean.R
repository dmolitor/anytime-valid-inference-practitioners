library(dplyr)
library(here)
library(purrr)
library(readr)

clayton <- list.files(
  here("data-raw", "clayton_apsr_2026"),
  pattern = "Agg[.]csv$",
  full.names = TRUE
) |>
  map_dfr(\(path) read_csv(path, show_col_types = FALSE)) |>
  mutate(
    condition_code = coalesce(
      as.numeric(treat),
      parse_number(Vignettes_DO)
    )
  ) |>
  transmute(
    respondent_id = row_number(),
    issue = factor(
      if_else(
        condition_code <= 3,
        "Sexual harassment",
        "Animal mistreatment"
      ),
      levels = c("Sexual harassment", "Animal mistreatment")
    ),
    treatment = factor(
      (condition_code - 1) %% 3 + 1,
      levels = 1:3,
      labels = c(
        "All-male",
        "Gender-balanced",
        "Quota-elected gender-balanced"
      )
    ),
    substantive_legitimacy = as.numeric(SubLegStand),
    procedural_legitimacy = as.numeric(ProLegStand),
    country = factor(coalesce(Country, QCOUNTRY))
  )

usethis::use_data(clayton, overwrite = TRUE)
