library(dplyr)
library(here)
library(readr)
library(usethis)

respondents <- read_csv(
  here("data-raw", "bansak_apsr_2021", "respdata_svy2.csv"),
  show_col_types = FALSE
) |>
  select(ResponseId, cty)

weights <- bind_rows(
  read_csv(
    here("data-raw", "bansak_apsr_2021", "weights_it.csv"),
    show_col_types = FALSE
  ),
  read_csv(
    here("data-raw", "bansak_apsr_2021", "weights_sp.csv"),
    show_col_types = FALSE
  )
)

spending_labels <- paste("Cut", c("0-5", "6-10", "11-15", "16-20", "21-25", "26-30"))
tax_labels <- paste("Increase", c("0-5", "6-10", "11-15", "16-20", "21-25", "26-30"))

bansak <- read_csv(
  here("data-raw", "bansak_apsr_2021", "conjdata_svy2.csv"),
  show_col_types = FALSE
) |>
  left_join(respondents, by = "ResponseId", relationship = "many-to-one") |>
  left_join(weights, by = "ResponseId", relationship = "many-to-one") |>
  filter(
    profs %in% c("A1", "A2", "B1", "B2", "C1", "C2", "D1", "D2", "E1", "E2") |
      conj_trt %in% c("AC", "BC")
  ) |>
  transmute(
    respondent_id = ResponseId,
    country = factor(cty),
    support = as.numeric(rate > 5.5),
    defense_cuts = cut(-att_defe, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = spending_labels),
    education_cuts = cut(-att_educ, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = spending_labels),
    welfare_cuts = cut(-att_welf, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = spending_labels),
    public_job_cuts = cut(-att_jobs, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = spending_labels),
    pension_cuts = cut(-att_pens, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = spending_labels),
    income_tax = cut(att_inct, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = tax_labels),
    sales_tax = cut(att_salt, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = tax_labels),
    corporate_tax = cut(att_cort, c(0, 5, 10, 15, 20, 25, 30),
      include.lowest = TRUE, labels = tax_labels),
    weight = weight
  )

use_data(bansak, overwrite = TRUE)
