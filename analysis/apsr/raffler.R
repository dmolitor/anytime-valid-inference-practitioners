suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(616231)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

oversight_controls <- c(
  "opposition",
  "education",
  "wealth",
  "cognition",
  "female",
  "schools_monitored",
  "monitoring_experience",
  "prior_transfer",
  "council_education",
  "council_public_mindedness",
  "public_mindedness",
  "primary_completion",
  "subcounty_fraction",
  "population",
  "age",
  "unemployment",
  "procurement_payment",
  "procurement_law",
  "prior_promise",
  "ruling_party_relation",
  "vote_margin",
  "local_vote_margin",
  "candidate_count",
  "local_candidate_count",
  "t_educyr_st",
  "t_wealthindex_st",
  "t_cog_st",
  "t_female_st",
  "t_mtrschl_count_b_st",
  "t_wtch_b_st",
  "t_transferany_b_st",
  "t_educyr_t_scavg_st",
  "t_drsum_t_scavg_st",
  "t_allgamepub_st",
  "t_primary_comp_sc_st",
  "t_sc_frac_st",
  "t_pop_sc_st",
  "t_age_sc_st",
  "t_unemployed_share_sc_st",
  "t_procsub_pay_b_st",
  "t_lawyn_b_st",
  "t_promhw_b_st",
  "t_rel_b_st",
  "t_avgvotemargin_st",
  "t_lc3votemargin_st",
  "t_avgnumcand_st",
  "t_lc3numcand_st",
  "quality_group",
  "district"
)

pooled_controls <- c(
  "education",
  "opposition_share",
  "wealth",
  "cognition",
  "female",
  "public_mindedness_scale",
  "schools_monitored",
  "monitoring_experience",
  "prior_transfer",
  "council_education",
  "council_public_mindedness",
  "t_educyr_st",
  "t_shareopp_st",
  "t_wealthindex_st",
  "t_cog_st",
  "t_female_st",
  "t_drsum_st",
  "t_mtrschl_count_b_st",
  "t_wtch_b_st",
  "t_transferany_b_st",
  "t_educyr_t_scavg_st",
  "t_drsum_t_scavg_st",
  "quality_group",
  "district"
)

service_controls <- c(
  "education",
  "opposition_share",
  "wealth",
  "cognition",
  "female",
  "public_mindedness",
  "schools_monitored",
  "monitoring_experience",
  "prior_transfer",
  "council_education",
  "council_public_mindedness",
  "procurement_payment",
  "procurement_steps",
  "budget_stages",
  "prior_presence",
  "ruling_party_relation",
  "primary_completion",
  "subcounty_fraction",
  "population",
  "age",
  "unemployment",
  "local_vote_margin",
  "local_candidate_count",
  "vote_margin",
  "candidate_count",
  "t_educyr_scavg_stfs",
  "t_shareopp_stfs",
  "t_wealthindex_scavg_stfs",
  "t_cog_scavg_stfs",
  "t_female_scavg_stfs",
  "t_drsum_scavg_stfs",
  "t_mtrschl_count_b_scavg_stfs",
  "t_wtch_b_scavg_stfs",
  "t_transferany_b_scavg_stfs",
  "t_educyr_t_scavg_stfs",
  "t_drsum_t_scavg_stfs",
  "t_procsub_pay_b_scavg_stfs",
  "t_procsteps_count_b_scavg_stfs",
  "t_bdgstg_count_b_scavg_stfs",
  "t_pres_b_scavg_stfs",
  "t_rel_b_scavg_stfs",
  "t_primary_comp_sc_stfs",
  "t_sc_frac_stfs",
  "t_pop_sc_stfs",
  "t_age_sc_stfs",
  "t_unemployed_share_sc_stfs",
  "t_lc3votemargin_stfs",
  "t_lc3numcand_stfs",
  "t_avgvotemargin_stfs",
  "t_avgnumcand_stfs",
  "service_sector",
  "quality_group",
  "district"
)

# REVIEW TARGET 1: main-text Table 1, column 1's preferred specification for
# the treatment effect on the Knowledge Index: 0.065 (SE 0.024). Columns 2--4
# are robustness specifications of this same estimand and are not duplicated.
# The official model absorbs district effects and clusters SEs by subcounty.
raffler_table1_findings <- analyze_spec(
  raffler$oversight,
  reformulate(
    c("treatment", "knowledge_baseline", pooled_controls),
    "knowledge"
  ),
  "treatment",
  "Table 1: knowledge index",
  "Raffler (2022)",
  cluster = "cluster_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 10
)

# REVIEW TARGET 2: all four treatment effects in main-text Table 2: the pooled
# Political Oversight Index and its Monitoring, Access, and Repercussions
# subindices. Compare the fixed-sample estimates with the Treatment row.
oversight_outcomes <- c(
  political_oversight = "Political oversight index",
  monitoring = "Monitoring subindex",
  financial_access = "Access subindex",
  repercussions = "Repercussions subindex"
)

raffler_table2_findings <- bind_rows(lapply(
  names(oversight_outcomes),
  function(outcome) {
    analyze_spec(
      raffler$oversight,
      reformulate(c("treatment", pooled_controls), outcome),
      "treatment",
      paste("Table 2", oversight_outcomes[[outcome]], sep = ": "),
      "Raffler (2022)",
      cluster = "cluster_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 10
    )
  }
))

# Recode alignment so the coefficient on `treatment` is the published linear
# combination Treat + Treat x Not aligned: the treatment effect in nonaligned
# local governments.
# REVIEW TARGET 3: all four nonaligned-government effects in the bottom panel
# of main-text Table 3. Compare with the Estimate (Treat + Treat * Not aligned)
# row: 0.252, 0.289, 0.208, and 0.229.
oversight_by_alignment <- filter(
  raffler$oversight,
  !is.na(published_alignment_interaction)
)

raffler_table3_findings <- bind_rows(lapply(
  names(oversight_outcomes),
  function(outcome) {
    analyze_spec(
      oversight_by_alignment,
      reformulate(
        c("treatment", "aligned", "treatment:aligned", oversight_controls),
        outcome
      ),
      "treatment",
      paste(
        "Table 3 nonaligned governments",
        oversight_outcomes[[outcome]],
        sep = ": "
      ),
      "Raffler (2022)",
      cluster = "cluster_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 10
    )
  }
))

# REVIEW TARGET 4: all four nonaligned-government effects in the bottom panel
# of main-text Table 4. Compare with the Estimate (Treat + Treat * Not aligned)
# row: 0.285, 0.407, 0.317, and 0.443. The outcomes are combined satisfaction,
# staff satisfaction, LC1 satisfaction, and enumerator-observed quality.
service_outcomes <- c(
  satisfaction_all = "Combined satisfaction index",
  satisfaction_staff = "Staff satisfaction index",
  satisfaction_lc1 = "LC1 satisfaction index",
  observed_quality = "Observed service quality"
)

raffler_table4_findings <- bind_rows(lapply(
  names(service_outcomes),
  function(outcome) {
    analyze_spec(
      raffler$service_quality,
      reformulate(
        c("treatment", "aligned", "treatment:aligned", service_controls),
        outcome
      ),
      "treatment",
      paste(
        "Table 4 nonaligned governments",
        service_outcomes[[outcome]],
        sep = ": "
      ),
      "Raffler (2022)",
      cluster = "cluster_id",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 10
    )
  }
))

raffler_findings <- bind_rows(
  raffler_table1_findings,
  raffler_table2_findings,
  raffler_table3_findings,
  raffler_table4_findings
)

write_csv(
  raffler_findings,
  here("tables", "apsr", "raffler.csv")
)
