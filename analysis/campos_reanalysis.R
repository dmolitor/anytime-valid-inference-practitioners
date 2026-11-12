suppressPackageStartupMessages({
  library(broom)
  library(dplyr)
  library(fixest)
  library(ggplot2)
  library(scales)

  suppressMessages({ devtools::load_all() })
})

# This script replicates the primary ATE point estimates from Campos-Mercade et al.
# but does so in an anytime-valid manner. We also include a null-hypothesis
# test by randomly permuting the assigned treatment and ensure our estimates
# cover the true null effect of 0.
#
# We estimate the effect of {a Monetary intervention} on
# {Vaccination uptake} and {Intentions to vaccinate}. To be crystal, cathedral clear,
# we replicate the regression estimates from (Figure 2, Row 1 "Incentives").


# -----------------------------------------------------------------------------
# This section literally just replicates the paper's reported
# estimates from Figures 2 and 3
# -----------------------------------------------------------------------------

suppressMessages({
  controls <- c(
    "female",
    "age_group * region",
    "covid_risk_group",
    "civil_status",
    "has_children",
    "education",
    "occupation",
    "mother_birth_region",
    "father_birth_region",
    "monthly_income_sek"
  )

  all_treatments <- c(
    "monetary_incentive",
    "social_impact_nudge",
    "argument_nudge",
    "information_nudge",
    "no_reminders"
  )

  estimate_effects <- function(outcome, treatments) {
    feols(
      reformulate(c(treatments, controls), response = outcome),
      data = campos_mercade,
      vcov = "hetero"
    )
  }

  # Figure 2
  figure_2_models <- list(
    vaccination_uptake = estimate_effects(
      "vaccination_uptake",
      all_treatments
    ),
    vaccination_intention = estimate_effects(
      "vaccination_intention",
      all_treatments
    ),
    vaccination_uptake_pooled_nudge = estimate_effects(
      "vaccination_uptake",
      c("monetary_incentive", "pooled_nudge", "no_reminders")
    ),
    vaccination_intention_pooled_nudge = estimate_effects(
      "vaccination_intention",
      c("monetary_incentive", "pooled_nudge", "no_reminders")
    )
  )

  # Figure 3
  figure_3_models <- list(
    appointment_link_click = estimate_effects(
      "appointment_link_click",
      all_treatments[all_treatments != "no_reminders"]
    ),
    appointment_link_click_pooled_nudge = estimate_effects(
      "appointment_link_click",
      c("monetary_incentive", "pooled_nudge")
    )
  )

  tidy_effects <- function(model, figure, outcome, terms) {
    tidy(model, conf.int = TRUE, conf.level = 0.90) |>
      filter(term %in% terms) |>
      transmute(
        figure,
        outcome,
        treatment = term,
        estimate = 100 * estimate,
        std_error = 100 * std.error,
        conf_low = 100 * conf.low,
        conf_high = 100 * conf.high,
        p_value = p.value,
        n = nobs(model)
      )
  }

  treatment_effect_results <- bind_rows(
    tidy_effects(
      figure_2_models$vaccination_uptake,
      "Figure 2", "vaccination_uptake", all_treatments
    ),
    tidy_effects(
      figure_2_models$vaccination_uptake_pooled_nudge,
      "Figure 2", "vaccination_uptake", "pooled_nudge"
    ),
    tidy_effects(
      figure_2_models$vaccination_intention,
      "Figure 2", "vaccination_intention", all_treatments
    ),
    tidy_effects(
      figure_2_models$vaccination_intention_pooled_nudge,
      "Figure 2", "vaccination_intention", "pooled_nudge"
    ),
    tidy_effects(
      figure_3_models$appointment_link_click,
      "Figure 3", "appointment_link_click",
      all_treatments[all_treatments != "no_reminders"]
    ),
    tidy_effects(
      figure_3_models$appointment_link_click_pooled_nudge,
      "Figure 3", "appointment_link_click", "pooled_nudge"
    )
  ) |>
    mutate(
      outcome = factor(
        outcome,
        levels = c(
          "vaccination_uptake",
          "vaccination_intention",
          "appointment_link_click"
        )
      ),
      treatment = factor(
        treatment,
        levels = c(
          "monetary_incentive",
          "pooled_nudge",
          "social_impact_nudge",
          "argument_nudge",
          "information_nudge",
          "no_reminders"
        )
      )
    ) |>
    arrange(figure, outcome, treatment) |>
    mutate(across(c(outcome, treatment), as.character))

  # Plot it
  plots <- list()
  for (figure_label in c("Figure 2", "Figure 3")) {
    p <- ggplot(
      filter(treatment_effect_results, figure == figure_label),
      aes(
        x = treatment,
        y = estimate,
        ymin = conf_low,
        ymax = conf_high,
        shape = outcome
      )
    ) +
    geom_point(position = position_dodge(width = 0.3)) +
    geom_errorbar(position = position_dodge(width = 0.3), width = 0.001) +
    geom_hline(yintercept = 0, linetype = "solid") +
    scale_x_discrete(
      limits = rev(c(
        "monetary_incentive",
        "pooled_nudge",
        "social_impact_nudge",
        "argument_nudge",
        "information_nudge",
        "no_reminders"
      ))
    ) +
    scale_y_continuous(labels = label_percent(scale = 1)) +
    coord_flip() +
    labs(
      y = "Regression estimated impact (percentage points)",
      x = "",
      shape = ""
    ) +
    theme_minimal() +
    theme(
      legend.position = "top"
    )
    plots[[figure_label]] <- p
  }
})

campos_point_est <- filter(
    treatment_effect_results,
    figure == "Figure 2",
    treatment == "monetary_incentive"
  ) |>
  select(outcome, estimate) |>
  rename(truth = estimate) |>
  mutate(
    truth = truth/100,
    outcome = case_when(
      outcome == "vaccination_uptake" ~ "Vaccination uptake",
      TRUE ~ "Intention to vaccinate"
    )
  )


# -------------------------------------------------------------------------------
# This section re-analyzes the main ATE estimates for the {Monetary incentive} on
# both the {Vaccination Uptake} and {Intent to Vaccinate} outcomes. It does so in
# an anytime-valid manner, generating estimates every 200 new survey respondents
# (ordered by survey recruitment date).
# -------------------------------------------------------------------------------

campos_df <- campos_mercade |>
  mutate(
    y = vaccination_intention,
    outcome = "Intention to vaccinate"
  ) |>
  bind_rows(
    campos_mercade |>
      mutate(
        y = vaccination_uptake,
        outcome = "Vaccination uptake"
      )
  ) |>
  rename(treatment = monetary_incentive)

# Figures 2 and 3 report normal-based 90% confidence intervals, implying a
# two-sided 10% significance level for the corresponding rejection decision.
campos_alpha <- 0.10

# Reanalyze anytime-valid
av_df <- av_reanalyze(
  formula = reformulate(
    # The formula includes dummies for all interventions
    # since we're using the pooled dataframe
    # (includes multiple interventions beyond monetary)
    c("treatment", all_treatments[-1], controls),
    response = "y"
  ),
  data = campos_df,
  group = "outcome",
  vcov_estimator = "HC1",
  alpha = campos_alpha,
  alternative = "two.sided",
  eval_n = 200
)

# Plot it!
campos_plot <- plot(
  x = av_df,
  y = campos_point_est,
  by = "outcome"
)
campos_plot <- campos_plot +
  coord_cartesian(ylim = c(-0.1, 0.2)) +
  scale_y_continuous(labels = label_percent()) +
  scale_fill_manual(values = c("Intention to vaccinate" = "#698C7D", "Vaccination uptake" = "#A44C3D")) +
  scale_color_manual(values = c("Intention to vaccinate" = "#698C7D", "Vaccination uptake" = "#A44C3D")) +
  theme(panel.grid.minor = element_blank())

ggsave(
  here::here("figures", "campos_reanalysis.png"),
  plot = campos_plot,
  width = 4,
  height = 5,
  dpi = 500
)

# -------------------------------------------------------------------------------
# This section performs a null test of the main ATE estimates analyzed above.
# It does so by randomly permuting treatment assignment to ensure that the
# expected ATE of 0 holds in both samples. We analyze the data in the same
# manner as above and determine that our confidence sets always cover
# the ATE of 0.
# -------------------------------------------------------------------------------

campos_df_permuted <- campos_df |>
  group_by(outcome) |>
  mutate(treatment = shuffle(treatment)) |>
  ungroup()

# Reanalyze anytime-valid with permuted data
av_df_permuted <- av_reanalyze(
  formula = reformulate(
    # The formula includes dummies for all interventions
    # since we're using the pooled dataframe
    # (includes multiple interventions beyond monetary)
    c("treatment", all_treatments[-1], controls),
    response = "y"
  ),
  data = campos_df_permuted,
  group = "outcome",
  vcov_estimator = "HC1",
  alpha = campos_alpha,
  alternative = "two.sided",
  eval_n = 200
)

# Plot it!
campos_permuted_plot <- plot(
  x = av_df_permuted,
  y = tribble(
    ~outcome , ~truth,
    "Intention to vaccinate", 0,
    "Vaccination uptake", 0
  ),
  by = "outcome"
)
campos_permuted_plot <- suppressWarnings({
  campos_permuted_plot +
  coord_cartesian(ylim = c(-0.25, 0.25)) +
  scale_y_continuous(labels = label_percent()) +
  scale_fill_manual(values = c("Intention to vaccinate" = "#698C7D", "Vaccination uptake" = "#A44C3D")) +
  scale_color_manual(values = c("Intention to vaccinate" = "#698C7D", "Vaccination uptake" = "#A44C3D")) +
  theme(panel.grid.minor = element_blank())
})

suppressWarnings({
  ggsave(
    here::here("figures", "campos_reanalysis_permuted.png"),
    plot = campos_permuted_plot,
    width = 4,
    height = 5,
    dpi = 500
  )
})


# -------------------------------------------------------------------------------
# Save one standardized row per reanalyzed finding
# -------------------------------------------------------------------------------

campos_fixed_findings <- treatment_effect_results |>
  filter(
    figure == "Figure 2",
    treatment == "monetary_incentive",
    outcome %in% c("vaccination_uptake", "vaccination_intention")
  ) |>
  transmute(
    outcome = case_when(
      outcome == "vaccination_uptake" ~ "Vaccination uptake",
      TRUE ~ "Intention to vaccinate"
    ),
    fixed_estimate = estimate,
    fixed_rejected = p_value < campos_alpha
  )

campos_findings <- av_df |>
  group_by(outcome) |>
  summarize(
    av_final_estimate = 100 * estimate[which.max(n)],
    av_rejected = any(stat_sig),
    first_rejection_n = if (any(stat_sig)) min(n[stat_sig]) else NA_integer_,
    full_n = max(n),
    .groups = "drop"
  ) |>
  left_join(
    campos_fixed_findings,
    by = "outcome",
    relationship = "one-to-one"
  ) |>
  transmute(
    study = "Campos-Mercade et al. (2021)",
    finding = paste0("Monetary incentive on ", tolower(outcome)),
    fixed_estimate,
    fixed_rejected,
    av_final_estimate,
    av_rejected,
    first_rejection_n,
    full_n
  )

dir.create(here::here("tables"), showWarnings = FALSE)
utils::write.csv(
  campos_findings,
  here::here("tables", "campos_findings.csv"),
  row.names = FALSE,
  na = ""
)
