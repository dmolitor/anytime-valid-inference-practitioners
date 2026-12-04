library(dplyr)
library(here)
library(readr)
library(usethis)

graham <- read_tsv(
  here("data-raw", "graham_apsr_2020", "data_experiment.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = id,
    candidate_won = c_win,
    female_difference = diff_sex_Female,
    asian_difference = diff_race_Asian,
    black_difference = diff_race_Black,
    hispanic_difference = diff_race_Hispanic,
    farmer_difference = diff_pro_Farmer,
    lawyer_difference = diff_pro_Lawyer,
    legislative_staffer_difference = diff_pro_Legislative_staffer,
    police_officer_difference = diff_pro_Police_officer,
    army_veteran_difference = diff_pro_Served_in_the_army,
    navy_veteran_difference = diff_pro_Served_in_the_navy,
    small_business_owner_difference = diff_pro_Small_business_owner,
    teacher_difference = diff_pro_Teacher,
    different_party_difference = -diff_respParty,
    economic_policy_difference = -diff_p1_rate,
    social_policy_difference = -diff_p2_rate,
    neutral_committee_structure_difference = diff_dem_code_g_committee,
    neutral_legislative_staff_difference = diff_dem_code_g_officestructure,
    neutral_legislative_procedure_difference = diff_dem_code_g_procedure,
    neutral_program_evaluation_difference = diff_dem_code_g_progEval,
    neutral_record_keeping_difference = diff_dem_code_g_record,
    neutral_legislative_schedule_difference = diff_dem_code_g_schedule,
    undemocratic_ban_protests_difference = diff_dem_code_u_banProtest,
    undemocratic_ignore_courts_difference = diff_dem_code_u_court,
    undemocratic_executive_order_difference = diff_dem_code_u_execRule,
    undemocratic_gerrymander_2_difference = diff_dem_code_u_gerry2,
    undemocratic_gerrymander_10_difference = diff_dem_code_u_gerry10,
    undemocratic_prosecute_journalists_difference =
      diff_dem_code_u_journalists,
    undemocratic_close_polling_stations_difference =
      diff_dem_code_u_limitVote,
    negative_valence_extramarital_affairs_difference = diff_dem_code_v_affair,
    negative_valence_underpaid_taxes_difference = diff_dem_code_v_tax,
    weight
  )

use_data(graham, overwrite = TRUE)
