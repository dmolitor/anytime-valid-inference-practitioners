library(dplyr)
library(here)
library(readr)
library(usethis)

oversight <- read_tsv(
  here("data-raw", "raffler_apsr_2022", "main.tab"),
  show_col_types = FALSE
) |>
  filter(tech == 0) |>
  transmute(
    cluster_id = factor(iddissc),
    district = factor(iddis),
    quality_group = factor(qualgroup_add_orig),
    treatment = as.numeric(treatany),
    aligned = as.numeric(1 - notbothnrm),
    published_alignment_interaction = as.numeric(treat_notbothnrm),
    opposition = as.numeric(oppind),
    knowledge = as.numeric(knowledgeindex),
    knowledge_baseline = as.numeric(knowledgeindex_b),
    political_oversight = as.numeric(behaviorindex),
    monitoring = as.numeric(behaviorindex_mntr),
    financial_access = as.numeric(docsaccess_st),
    repercussions = as.numeric(behaviorindex_rep),
    education = as.numeric(educyr_st),
    opposition_share = as.numeric(shareopp_st),
    wealth = as.numeric(wealthindex_st),
    cognition = as.numeric(cog_st),
    female = as.numeric(female_st),
    public_mindedness_scale = as.numeric(drsum_st),
    schools_monitored = as.numeric(mtrschl_count_b_st),
    monitoring_experience = as.numeric(wtch_b_st),
    prior_transfer = as.numeric(transferany_b_st),
    council_education = as.numeric(educyr_t_scavg_st),
    council_public_mindedness = as.numeric(drsum_t_scavg_st),
    public_mindedness = as.numeric(allgamepub_st),
    primary_completion = as.numeric(primary_comp_sc_st),
    subcounty_fraction = as.numeric(sc_frac_st),
    population = as.numeric(pop_sc_st),
    age = as.numeric(age_sc_st),
    unemployment = as.numeric(unemployed_share_sc_st),
    procurement_payment = as.numeric(procsub_pay_b_st),
    procurement_law = as.numeric(lawyn_b_st),
    prior_promise = as.numeric(promhw_b_st),
    ruling_party_relation = as.numeric(rel_b_st),
    vote_margin = as.numeric(avgvotemargin_st),
    local_vote_margin = as.numeric(lc3votemargin_st),
    candidate_count = as.numeric(avgnumcand_st),
    local_candidate_count = as.numeric(lc3numcand_st),
    across(
      all_of(c(
        "t_educyr_st", "t_shareopp_st", "t_wealthindex_st", "t_cog_st",
        "t_female_st", "t_drsum_st",
        "t_mtrschl_count_b_st", "t_wtch_b_st", "t_transferany_b_st",
        "t_educyr_t_scavg_st", "t_drsum_t_scavg_st", "t_allgamepub_st",
        "t_primary_comp_sc_st", "t_sc_frac_st", "t_pop_sc_st", "t_age_sc_st",
        "t_unemployed_share_sc_st", "t_procsub_pay_b_st", "t_lawyn_b_st",
        "t_promhw_b_st", "t_rel_b_st", "t_avgvotemargin_st",
        "t_lc3votemargin_st", "t_avgnumcand_st", "t_lc3numcand_st"
      )),
      identity
    )
  )

service_quality <- read_tsv(
  here("data-raw", "raffler_apsr_2022", "projects.tab"),
  show_col_types = FALSE
) |>
  filter(post == 1) |>
  transmute(
    cluster_id = factor(iddissc),
    district = factor(iddis),
    service_sector = factor(psect),
    quality_group = factor(qualgroup_add_orig),
    treatment = as.numeric(treatany),
    aligned = as.numeric(1 - notbothnrm),
    published_alignment_interaction = as.numeric(treat_notbothnrm),
    satisfaction_all = as.numeric(satindex_el_i),
    satisfaction_staff = as.numeric(ben_satindex_el_i),
    satisfaction_lc1 = as.numeric(lc_satindex_el_i),
    observed_quality = as.numeric(enum_qual_st_i),
    education = as.numeric(educyr_scavg_stfs),
    opposition_share = as.numeric(shareopp_stfs),
    wealth = as.numeric(wealthindex_scavg_stfs),
    cognition = as.numeric(cog_scavg_stfs),
    female = as.numeric(female_scavg_stfs),
    public_mindedness = as.numeric(drsum_scavg_stfs),
    schools_monitored = as.numeric(mtrschl_count_b_scavg_stfs),
    monitoring_experience = as.numeric(wtch_b_scavg_stfs),
    prior_transfer = as.numeric(transferany_b_scavg_stfs),
    council_education = as.numeric(educyr_t_scavg_stfs),
    council_public_mindedness = as.numeric(drsum_t_scavg_stfs),
    procurement_payment = as.numeric(procsub_pay_b_scavg_stfs),
    procurement_steps = as.numeric(procsteps_count_b_scavg_stfs),
    budget_stages = as.numeric(bdgstg_count_b_scavg_stfs),
    prior_presence = as.numeric(pres_b_scavg_stfs),
    ruling_party_relation = as.numeric(rel_b_scavg_stfs),
    primary_completion = as.numeric(primary_comp_sc_stfs),
    subcounty_fraction = as.numeric(sc_frac_stfs),
    population = as.numeric(pop_sc_stfs),
    age = as.numeric(age_sc_stfs),
    unemployment = as.numeric(unemployed_share_sc_stfs),
    local_vote_margin = as.numeric(lc3votemargin_stfs),
    local_candidate_count = as.numeric(lc3numcand_stfs),
    vote_margin = as.numeric(avgvotemargin_stfs),
    candidate_count = as.numeric(avgnumcand_stfs),
    across(
      all_of(c(
        "t_educyr_scavg_stfs", "t_shareopp_stfs", "t_wealthindex_scavg_stfs",
        "t_cog_scavg_stfs", "t_female_scavg_stfs", "t_drsum_scavg_stfs",
        "t_mtrschl_count_b_scavg_stfs", "t_wtch_b_scavg_stfs",
        "t_transferany_b_scavg_stfs", "t_educyr_t_scavg_stfs",
        "t_drsum_t_scavg_stfs", "t_procsub_pay_b_scavg_stfs",
        "t_procsteps_count_b_scavg_stfs", "t_bdgstg_count_b_scavg_stfs",
        "t_pres_b_scavg_stfs", "t_rel_b_scavg_stfs",
        "t_primary_comp_sc_stfs", "t_sc_frac_stfs", "t_pop_sc_stfs",
        "t_age_sc_stfs", "t_unemployed_share_sc_stfs", "t_lc3votemargin_stfs",
        "t_lc3numcand_stfs", "t_avgvotemargin_stfs", "t_avgnumcand_stfs"
      )),
      identity
    )
  )

raffler <- list(
  oversight = oversight,
  service_quality = service_quality
)

use_data(raffler, overwrite = TRUE)
