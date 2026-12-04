suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(286140)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: main-text Figures 6 and 7 and Supplementary Tables F1 and F2.
# Figure 6's treatment effects appear directly in Table F1. Figure 7 reports
# the own-support slope separately under information alone and information plus
# self-awareness. Table F2 does NOT print the latter slope directly: it prints
# the information slope and the interaction/change in slope. Thus, the Figure 7
# information-plus-self-awareness slopes are 3.10 - 0.95 = 2.14 for
# self-determination, 4.54 - 1.17 = 3.37 for cow horns, and 3.77 - 1.04 = 2.73
# pooled (minor differences reflect using the unrounded coefficients). Both
# figures display 95% confidence intervals, implying two-sided alpha = 0.05.
figure6_topic <- bind_rows(lapply(split(pereira, pereira$topic), function(data_topic) {
  topic <- as.character(first(data_topic$topic))
  analyze_spec(
    data_topic,
    majority_correct ~ info + info_self_awareness,
    c("info", "info_self_awareness"),
    paste(topic, c("information", "information plus self-awareness"), sep = ": "),
    "Pereira (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
}))

figure6_pooled <- analyze_spec(
  pereira,
  majority_correct ~ info + info_self_awareness + topic,
  c("info", "info_self_awareness"),
  c("Pooled: information", "Pooled: information plus self-awareness"),
  "Pereira (2021)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 50
)

projection_data <- pereira |>
  filter(control == 0) |>
  mutate(
    treatment_group = factor(
      if_else(info == 1, "Information", "Information plus self-awareness"),
      levels = c("Information", "Information plus self-awareness")
    )
  )

figure7_topic <- bind_rows(lapply(split(projection_data, projection_data$topic), function(data_topic) {
  topic <- as.character(first(data_topic$topic))
  analyze_spec(
    data_topic,
    prediction ~ 0 + treatment_group + treatment_group:own_support,
    c(
      "treatment_groupInformation:own_support",
      "treatment_groupInformation plus self-awareness:own_support"
    ),
    paste(
      topic,
      c("information slope", "information plus self-awareness slope"),
      sep = ": "
    ),
    "Pereira (2021)",
    vcov_estimator = NULL,
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = 50
  )
}))

figure7_pooled <- analyze_spec(
  projection_data,
  prediction ~ 0 + treatment_group + treatment_group:own_support + topic,
  c(
    "treatment_groupInformation:own_support",
    "treatment_groupInformation plus self-awareness:own_support"
  ),
  c("Pooled: information slope", "Pooled: information plus self-awareness slope"),
  "Pereira (2021)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 50
)

pereira_findings <- bind_rows(
  figure6_topic,
  figure6_pooled,
  figure7_topic,
  figure7_pooled
)

write_csv(
  pereira_findings,
  here("tables", "apsr", "pereira.csv")
)
