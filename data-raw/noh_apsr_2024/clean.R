library(dplyr)
library(here)
library(readr)
library(usethis)

noh <- read_tsv(
  here("data-raw", "noh_apsr_2024", "algeria.tab"),
  show_col_types = FALSE
) |>
  filter(att_correct == 1) |>
  transmute(
    treatment = factor(
      experiment,
      levels = c("Control", "Women", "Regime", "Trade-Off")
    ),
    quota_support = as.numeric(quota),
    female = as.numeric(sex),
    age = as.numeric(age),
    education = as.numeric(edu),
    income = as.numeric(inc),
    married = as.numeric(married),
    unemployed = as.numeric(unemp),
    student = as.numeric(student),
    urban = as.numeric(urban),
    amazigh = as.numeric(amazigh),
    heard_of_quota = as.numeric(heard),
    knows_quota_timing = as.numeric(when_right),
    economy = as.numeric(econ),
    democracy_best = as.numeric(dembest),
    protest_support = as.numeric(prot),
    gender_egalitarian = as.numeric(egal),
    islamist = as.numeric(isl)
  )

use_data(noh, overwrite = TRUE)
