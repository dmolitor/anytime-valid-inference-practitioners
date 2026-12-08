suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(618763)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Figure 4 and Appendix Tables B10--B13. Appendix B is in
# `LD-appendix-SM.pdf` in the Harvard Dataverse replication archive (https://dataverse.harvard.edu/api/access/datafile/7532550);
# it is not included in the shorter supporting-material file on the APSR website.
# Replicate every study-specific support effect plotted for Studies 1, 2, 4,
# and 5, separately for text/video and full/attentive samples. The plotted
# pooled markers are precision-weighted meta-estimates rather than coefficients
# from an individual
# experimental regression, so they are not defined as findings here.
#
# REVIEW TARGET: Table 2 and Appendix Table B16. Replicate every reported
# treatment effect on trust in media for Studies 1, 2, 4, and 5.
#
# REVIEW TARGET: Table 3 and Appendix Table B17. Replicate both treatment
# effects on support, belief, and trust in Study 3, using apology as the
# reference condition. The paper reports two-sided p-values at alpha = 0.05 and
# uses HC2 robust SEs via estimatr::lm_robust()/regrrr::starprep().
schiff_alpha <- 0.05
schiff_eval_n <- 50
schiff_study <- "Schiff et al. (2025)"
schiff_controls <- c(
  "party", "gender", "race", "age", "education", "income", "region",
  "media_literacy", "digital_literacy"
)
support_formula <- reformulate(
  c("treatment", schiff_controls),
  response = "support"
)

figure_4_specs <- list(
  list(
    study = 1L, experiment = 1L, media = "Text",
    terms = c("treatmentInfo. Uncertain", "treatmentOpp. Rally"),
    treatments = c("Informational uncertainty", "Oppositional rallying")
  ),
  list(
    study = 1L, experiment = 1L, media = "Video",
    terms = c("treatmentInfo. Uncertain", "treatmentOpp. Rally"),
    treatments = c("Informational uncertainty", "Oppositional rallying")
  ),
  list(
    study = 2L, experiment = 1L, media = "Text",
    terms = "treatmentInfo. Uncertain",
    treatments = "Informational uncertainty"
  ),
  list(
    study = 2L, experiment = 2L, media = "Text",
    terms = "treatmentOpp. Rally",
    treatments = "Oppositional rallying"
  ),
  list(
    study = 4L, experiment = 1L, media = "Text",
    terms = c("treatmentInfo. Uncertain", "treatmentOpp. Rally"),
    treatments = c("Informational uncertainty", "Oppositional rallying")
  ),
  list(
    study = 4L, experiment = 1L, media = "Video",
    terms = c("treatmentInfo. Uncertain", "treatmentOpp. Rally"),
    treatments = c("Informational uncertainty", "Oppositional rallying")
  ),
  list(
    study = 5L, experiment = 1L, media = "Text",
    terms = c("treatmentInfo. Uncertain", "treatmentOpp. Rally"),
    treatments = c("Informational uncertainty", "Oppositional rallying")
  )
)

schiff_figure_4_findings <- bind_rows(lapply(
  c(FALSE, TRUE),
  function(attentive_only) {
    bind_rows(lapply(figure_4_specs, function(spec) {
      data_spec <- schiff |>
        filter(
          study == spec$study,
          experiment == spec$experiment,
          media_format == spec$media,
          !attentive_only | attentiveness == 2
        ) |>
        mutate(treatment = relevel(factor(treatment), ref = "Control"))

      analyze_spec(
        data_spec,
        support_formula,
        spec$terms,
        paste0(
          "Figure 4: Study ", spec$study, " ", spec$media, ", ",
          if_else(attentive_only, "attentive", "full"), ": ",
          spec$treatments, " on support"
        ),
        schiff_study,
        vcov_estimator = "HC2",
        alpha = schiff_alpha,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = schiff_eval_n
      )
    }))
  }
))

table_2_specs <- list(
  list(study = 1L, terms = c(
    "treatmentInfo. Uncertain", "treatmentOpp. Rally"
  )),
  list(study = 2L, terms = "treatmentInfo. Uncertain"),
  list(study = 4L, terms = c(
    "treatmentInfo. Uncertain", "treatmentOpp. Rally"
  )),
  list(study = 5L, terms = c(
    "treatmentInfo. Uncertain", "treatmentOpp. Rally"
  ))
)

schiff_table_2_findings <- bind_rows(lapply(table_2_specs, function(spec) {
  data_spec <- schiff |>
    filter(
      study == spec$study,
      experiment == 1,
      media_format == "Text"
    ) |>
    mutate(treatment = relevel(factor(treatment), ref = "Control"))
  treatment_labels <- c(
    "treatmentInfo. Uncertain" = "Informational uncertainty",
    "treatmentOpp. Rally" = "Oppositional rallying"
  )

  analyze_spec(
    data_spec,
    reformulate(c("treatment", schiff_controls), response = "trust"),
    spec$terms,
    paste0(
      "Table 2: Study ", spec$study, ": ",
      unname(treatment_labels[spec$terms]), " on trust in media"
    ),
    schiff_study,
    vcov_estimator = "HC2",
    alpha = schiff_alpha,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = schiff_eval_n
  )
}))

schiff_table_3 <- schiff |>
  filter(study == 3) |>
  mutate(treatment = relevel(factor(treatment), ref = "Apology"))
table_3_outcomes <- c(
  support = "support",
  belief = "belief in the scandal",
  trust = "trust in media"
)

schiff_table_3_findings <- bind_rows(lapply(
  names(table_3_outcomes),
  function(outcome) {
    analyze_spec(
      schiff_table_3,
      reformulate(c("treatment", schiff_controls), response = outcome),
      c("treatmentInfo. Uncertain", "treatmentSimple Denial"),
      paste0(
        "Table 3: ",
        c("Informational uncertainty", "Simple denial"),
        " versus apology on ", table_3_outcomes[[outcome]]
      ),
      schiff_study,
      vcov_estimator = "HC2",
      alpha = schiff_alpha,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = schiff_eval_n
    )
  }
))

schiff_findings <- bind_rows(
  schiff_figure_4_findings,
  schiff_table_2_findings,
  schiff_table_3_findings
)

write_csv(schiff_findings, here("tables", "apsr", "schiff.csv"))
