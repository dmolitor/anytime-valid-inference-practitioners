suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(896055)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
graham_eval_n <- 50

# REVIEW TARGET: every non-reference coefficient plotted in main-text Figure 7,
# "Effects of Candidate Attributes and Democracy Positions on a Candidate's
# Vote Share." The exact numerical estimates and uncertainty checks appear in
# Supplementary Section D.4.1, Table D.9, "Average marginal effect, numerical
# results."
# This is the authors' single joint weighted conjoint regression, with standard
# errors clustered by respondent. Table D.9's clustered SEs use estimatr's CR2
# correction; the required fixest cluster estimator differs only trivially at
# the fourth decimal place. The reference attributes are male, white,
# business executive, same party, and D+ board of elections. In their plotting
# code, the party and two policy coefficients are sign-reversed; the cleaned
# variables below use that displayed orientation so our estimates match Figure
# 7 and Table D.9 directly. The paper uses two-sided alpha = 0.05.
graham_conjoint_terms <- c(
  "female_difference",
  "asian_difference",
  "black_difference",
  "hispanic_difference",
  "farmer_difference",
  "lawyer_difference",
  "legislative_staffer_difference",
  "police_officer_difference",
  "army_veteran_difference",
  "navy_veteran_difference",
  "small_business_owner_difference",
  "teacher_difference",
  "different_party_difference",
  "economic_policy_difference",
  "social_policy_difference",
  "neutral_committee_structure_difference",
  "neutral_legislative_staff_difference",
  "neutral_legislative_procedure_difference",
  "neutral_program_evaluation_difference",
  "neutral_record_keeping_difference",
  "neutral_legislative_schedule_difference",
  "undemocratic_ban_protests_difference",
  "undemocratic_ignore_courts_difference",
  "undemocratic_executive_order_difference",
  "undemocratic_gerrymander_2_difference",
  "undemocratic_gerrymander_10_difference",
  "undemocratic_prosecute_journalists_difference",
  "undemocratic_close_polling_stations_difference",
  "negative_valence_extramarital_affairs_difference",
  "negative_valence_underpaid_taxes_difference"
)

graham_conjoint_labels <- c(
  "Female (reference: male)",
  "Asian (reference: white)",
  "Black (reference: white)",
  "Hispanic (reference: white)",
  "Farmer (reference: business executive)",
  "Lawyer (reference: business executive)",
  "Legislative staffer (reference: business executive)",
  "Police officer (reference: business executive)",
  "Served in the Army (reference: business executive)",
  "Served in the Navy (reference: business executive)",
  "Small business owner (reference: business executive)",
  "Teacher (reference: business executive)",
  "Different party (reference: same party)",
  "Economic policy",
  "Social policy",
  "D+ committee structure (reference: D+ board of elections)",
  "D+ legislative staff (reference: D+ board of elections)",
  "D+ legislative procedure (reference: D+ board of elections)",
  "D+ program evaluation (reference: D+ board of elections)",
  "D+ record-keeping practices (reference: D+ board of elections)",
  "D+ legislative schedule (reference: D+ board of elections)",
  "D- ban protests (reference: D+ board of elections)",
  "D- ignore courts (reference: D+ board of elections)",
  "D- executive order (reference: D+ board of elections)",
  "D- gerrymander by 2 (reference: D+ board of elections)",
  "D- gerrymander by 10 (reference: D+ board of elections)",
  "D- prosecute journalists (reference: D+ board of elections)",
  "D- close polling stations (reference: D+ board of elections)",
  "V- extramarital affairs (reference: D+ board of elections)",
  "V- underpaid taxes (reference: D+ board of elections)"
)

graham_conjoint_formula <- reformulate(
  graham_conjoint_terms,
  response = "candidate_won"
)

graham_findings <- analyze_spec(
  graham,
  graham_conjoint_formula,
  graham_conjoint_terms,
  paste0("Figure 7: ", graham_conjoint_labels),
  "Graham and Svolik (2020)",
  cluster = "respondent_id",
  weights = "weight",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = graham_eval_n
)

write_csv(graham_findings, here("tables", "apsr", "graham.csv"))
