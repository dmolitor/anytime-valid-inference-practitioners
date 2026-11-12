suppressPackageStartupMessages({
  library(broom)
  library(dplyr)
  library(fixest)
  library(ggplot2)
  library(tidytext)

  suppressMessages({ devtools::load_all() })
})

# This script replicates the treatment-effect estimates in panels A-C of
# Figure 2 in Voelkel et al. (2024) and reanalyzes them sequentially.

controls <- c(
  "gender",
  "age",
  "race",
  "education",
  "party",
  "partisan_identity",
  "supplier"
)

outcome_specs <- tibble(
  outcome = c(
    "partisan_animosity",
    "undemocratic_practices",
    "partisan_violence"
  ),
  outcome_label = c(
    "Partisan animosity",
    "Undemocratic practices",
    "Partisan violence"
  ),
  weight = c(
    "partisan_animosity_weight",
    "undemocratic_practices_weight",
    "partisan_violence_weight"
  )
)

estimate_effects <- function(outcome, weight) {
  data_outcome <- voelkel |>
    filter(!is.na(.data[[outcome]]))

  feols(
    reformulate(c("condition", controls), response = outcome),
    data = data_outcome,
    weights = stats::as.formula(paste("~", weight)),
    vcov = "hetero"
  )
}

voelkel_models <- Map(
  estimate_effects,
  outcome_specs$outcome,
  outcome_specs$weight
)
names(voelkel_models) <- outcome_specs$outcome

tidy_effects <- function(model, outcome) {
  tidy(model, conf.int = TRUE) |>
    filter(startsWith(term, "condition")) |>
    transmute(
      outcome,
      treatment = sub("^condition", "", term),
      estimate = 100 * estimate,
      std_error = 100 * std.error,
      conf_low = 100 * conf.low,
      conf_high = 100 * conf.high,
      p_value = p.value,
      n = nobs(model)
    )
}

# Published Figure 2 treatment-effect estimates, in percentage points.
voelkel_figure_2_results <- bind_rows(Map(
  tidy_effects,
  voelkel_models,
  outcome_specs$outcome_label
)) |>
  arrange(outcome, estimate)

(
  ggplot(
    voelkel_figure_2_results,
    aes(
      x = reorder_within(
        treatment,
        -estimate,  # descending within each outcome
        outcome
      ),
      y = estimate,
      ymin = conf_low,
      ymax = conf_high
    )
  ) +
  geom_point() +
  geom_errorbar(width = 0.001) +
  geom_hline(yintercept = 0, linetype = "solid") +
  labs(x = "", y = "") +
  scale_x_reordered() +
  coord_flip() +
  facet_wrap(~ outcome, nrow = 1, scales = "free") +
  theme_minimal() +
  theme(legend.position = "none")
)
ggsave(here::here("figures", "voelkel_original.png"), width = 13, height = 4)

# Reanalyze the 25 interventions in an anytime-valid manner.
intervention_terms <- paste0(
  "condition",
  setdiff(
    levels(voelkel$condition),
    c("Null Control", "Alternative Control")
  )
)

# The preregistered tests for the 25 interventions are one-sided at 5% in the
# hypothesized reduction direction.
voelkel_alpha <- 0.05

reanalyze_outcome <- function(outcome, outcome_label, weight) {
  data_outcome <- voelkel |>
    filter(!is.na(.data[[outcome]]))

  av_reanalyze(
    formula = reformulate(c("condition", controls), response = outcome),
    data = data_outcome,
    treat_column = intervention_terms,
    weights = weight,
    vcov_estimator = "HC1",
    alpha = voelkel_alpha,
    alternative = "less",
    eval_n = 300
  ) |>
    mutate(
      outcome = outcome_label,
      treatment = sub("^condition", "", term)
    )
}

voelkel_av_results <- bind_rows(Map(
  reanalyze_outcome,
  outcome_specs$outcome,
  outcome_specs$outcome_label,
  outcome_specs$weight
)) |>
  arrange(outcome, treatment, n)


# Save one standardized row per reanalyzed finding.
voelkel_fixed_findings <- voelkel_figure_2_results |>
  filter(treatment != "Alternative Control") |>
  transmute(
    outcome,
    treatment,
    fixed_estimate = estimate,
    fixed_rejected = if_else(
      estimate < 0,
      p_value / 2,
      1 - p_value / 2
    ) < voelkel_alpha
  )

voelkel_findings <- voelkel_av_results |>
  group_by(outcome, treatment) |>
  summarize(
    av_final_estimate = 100 * estimate[which.max(n)],
    av_rejected = any(stat_sig),
    first_rejection_n = if (any(stat_sig)) min(n[stat_sig]) else NA_integer_,
    full_n = max(n),
    .groups = "drop"
  ) |>
  left_join(
    voelkel_fixed_findings,
    by = c("outcome", "treatment"),
    relationship = "one-to-one"
  ) |>
  transmute(
    study = "Voelkel et al. (2024)",
    finding = paste0(treatment, " on ", tolower(outcome)),
    fixed_estimate,
    fixed_rejected,
    av_final_estimate,
    av_rejected,
    first_rejection_n,
    full_n
  )

dir.create(here::here("tables"), showWarnings = FALSE)
utils::write.csv(
  voelkel_findings,
  here::here("tables", "voelkel_findings.csv"),
  row.names = FALSE,
  na = ""
)
