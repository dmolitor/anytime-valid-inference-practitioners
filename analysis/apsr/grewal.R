suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(581749)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all ten marginal effects in main-text Figure 4, created from
# model 2 of Appendix Table A5 and unpacked in main-text Figures 5--9. In order
# below, the estimates are 0.3587, 0.0867, 0.0931, -0.0746, 0.0083, -0.1093,
# -0.0657, -0.0184, 0.0441, and 0.0075. The paper reports significance beginning
# at p < .10, so the matching inclusion threshold is alpha = 0.10.
grewal_terms <- c(
  "nonvio_senoff", "nonvio_rest", "frat_conscript", "frat_volunteer",
  "civcontrol_soldier", "civcontrol_rest", "prime_RU", "prime_UN",
  "oppose_old", "oppose_young"
)
grewal_controls <- c(
  "civwar", "islamist", "supp_sharia", "active", "conscript", "soldier",
  "junoff", "senoff", "branch2", "train_west", "train_russia", "train_china",
  "young", "sex", "edu", "urban_area", "employed", "student", "arabic",
  "econ1", "corr1", "dem", "supp_opp_parties", "continue", "protested",
  "preboutef", "post_exp", "mon", "federal_governorate"
)

grewal_findings <- analyze_spec(
  grewal,
  reformulate(c(grewal_terms, grewal_controls), "restraint"),
  grewal_terms,
  c(
    "Nonviolence: senior officers", "Nonviolence: rest of military",
    "Fraternization: conscripts", "Fraternization: volunteers",
    "Civilian control: soldiers", "Civilian control: rest of military",
    "Russian support prime", "United Nations prime",
    "Oppose 1992 coup: older", "Oppose 1992 coup: younger"
  ),
  "Grewal (2024)",
  alpha = 0.10,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 25
)

write_csv(grewal_findings, here("tables", "apsr", "grewal.csv"))
