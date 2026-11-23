suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(799849)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: the pooled and partisan experimental contrasts in main-text
# Figures 1 and 4. For Figure 1, compare Immigration Office with ICE Cooperation:
# the pooled estimate is 0.121 and the Democrat, Independent, and Republican
# estimates are 0.290, 0.125, and -0.093 in Appendix Table A6. The same pooled
# estimate also appears in Table A8, but A8's non-pooled columns stratify by
# ideology rather than the partisanship groups plotted in Figure 1. For Figure
# 4, Appendix Table A13 reports Access Open to All minus Control as -0.026,
# 0.005, -0.005, and -0.090 and Documented Only minus Control as 0.019, 0.000,
# -0.002, and 0.067 for the pooled, Democrat, Independent, and Republican
# samples, respectively. The figures display 95% intervals, so alpha = 0.05;
# HC2 reproduces the tables' robust difference-in-means uncertainty.
jimenez_parties <- c("Democrat", "Independent", "Republican")

jimenez_pooled_findings <- bind_rows(
  analyze_spec(
    jimenez,
    office_favorability ~ office_treatment,
    "office_treatmentImm Office",
    "Municipal immigration office vs ICE cooperation",
    "Jiménez and Vargas Nuñez (2024)",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  ),
  analyze_spec(
    jimenez,
    access_favorability ~ access_treatment,
    c("access_treatmentDoc Only", "access_treatmentAccess Undoc"),
    c("Documented-only access vs control", "Undocumented access vs control"),
    "Jiménez and Vargas Nuñez (2024)",
    vcov_estimator = "HC2",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 25
  )
)

jimenez_partisan_findings <- bind_rows(lapply(
  jimenez_parties,
  \(party_name) bind_rows(
    analyze_spec(
      filter(jimenez, party == party_name),
      office_favorability ~ office_treatment,
      "office_treatmentImm Office",
      paste0(
        "Figure 1 / Table A6: ", party_name,
        " - municipal immigration office vs ICE cooperation"
      ),
      "Jiménez and Vargas Nuñez (2024)",
      vcov_estimator = "HC2",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    ),
    analyze_spec(
      filter(jimenez, party == party_name),
      access_favorability ~ access_treatment,
      c("access_treatmentDoc Only", "access_treatmentAccess Undoc"),
      paste0(
        "Figure 4 / Table A13: ", party_name, " - ",
        c(
          "documented-only access vs control",
          "access open to all vs control"
        )
      ),
      "Jiménez and Vargas Nuñez (2024)",
      vcov_estimator = "HC2",
      alpha = 0.05,
      counterfactual_alphas = counterfactual_alphas,
      eval_n = 25
    )
  )
))

jimenez_findings <- bind_rows(
  jimenez_pooled_findings,
  jimenez_partisan_findings
)

write_csv(jimenez_findings, here("tables", "apsr", "jimenez.csv"))
