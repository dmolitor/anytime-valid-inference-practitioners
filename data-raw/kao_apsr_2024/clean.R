library(dplyr)
library(here)
library(usethis)

kao <- readRDS(here("data-raw", "kao_apsr_2024", "data_for_analysis.rds")) |>
  filter(d_issue_dv == 1) |>
  transmute(
    country = factor(x_cntry),
    gender_balanced = as.numeric(d_gen_bal),
    pro_women_decision = as.numeric(d_pro_dec),
    right_decision = as.numeric(scale(y_right_dec_ix)),
    committee_attitude = as.numeric(scale(y_att_comittee)),
    public_acceptance = as.numeric(scale(y_public_accept)),
    age = as.numeric(x_age),
    education = as.numeric(x_edu),
    male = as.numeric(x_male)
  )

use_data(kao, overwrite = TRUE)
