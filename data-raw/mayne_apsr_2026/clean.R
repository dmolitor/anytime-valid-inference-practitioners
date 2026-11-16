library(dplyr)
library(here)
library(readxl)

raw <- read_excel(
  here("data-raw", "mayne_apsr_2026", "Study 2 Source.xlsx"),
  guess_max = 10000
) |>
  mutate(
    respondent_id = ResponseId,
    first_code = sub("[|].*$", "", FL_10_DO),
    condition = factor(
      first_code,
      levels = paste0("FL_", 16:20),
      labels = c(
        "Status quo", "Three-party centripetal", "Three-party centrifugal",
        "Five-party centripetal", "Five-party centrifugal"
      )
    ),
    age = if_else(birth_year <= 2007, 2025 - birth_year, NA_real_),
    voice = case_when(
      first_code == "FL_16" ~ sq_voice,
      first_code == "FL_17" ~ thr_p_centrip_voice,
      first_code == "FL_18" ~ thr_p_centrif_voice,
      first_code == "FL_19" ~ fv_p_centrip_voice,
      first_code == "FL_20" ~ fv_p_centrif_voice
    ),
    governability = 10 - case_when(
      first_code == "FL_16" ~ sq_gov,
      first_code == "FL_17" ~ thr_p_centrip_gov,
      first_code == "FL_18" ~ thr_p_centrif_gov,
      first_code == "FL_19" ~ fv_p_centrip_gov,
      first_code == "FL_20" ~ fv_p_centrif_gov
    )
  ) |>
  transmute(
    respondent_id,
    condition = relevel(condition, ref = "Status quo"),
    gender = factor(gender),
    age,
    education = as.numeric(educ),
    voice,
    governability
  )

mayne <- raw
usethis::use_data(mayne, overwrite = TRUE)
