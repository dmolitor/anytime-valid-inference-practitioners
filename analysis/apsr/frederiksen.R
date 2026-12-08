suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(665419)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: Main-text Figure 1 and Appendix Tables A1-A2. Table A1
# supplies the five average effects of undemocratic behavior and competence.
# Table A2 supplies only the four interaction contrasts plotted in Figure 1;
# its reference-dependent base terms are not treated as separate findings.
# Both tables report respondent-clustered SEs and use two-sided stars beginning
# at p < 0.05.
frederiksen_alpha <- 0.05
frederiksen_eval_n <- 500
frederiksen_samples <- c("Pooled", "CZ", "MX", "SK", "UK", "US")
frederiksen_average_terms <- c(
  "undemocratic",
  "very_incompetent",
  "incompetent",
  "competent",
  "very_competent"
)
frederiksen_interaction_terms <- c(
  "undemocratic_very_incompetent",
  "undemocratic_incompetent",
  "undemocratic_competent",
  "undemocratic_very_competent"
)
frederiksen_average_labels <- c(
  "Undemocratic behavior",
  "Very incompetent",
  "Incompetent",
  "Competent",
  "Very competent"
)
frederiksen_interaction_labels <- c(
  "Undemocratic x very incompetent",
  "Undemocratic x incompetent",
  "Undemocratic x competent",
  "Undemocratic x very competent"
)

frederiksen_analysis <- frederiksen |>
  mutate(
    very_incompetent = as.numeric(competence == 1),
    incompetent = as.numeric(competence == 2),
    competent = as.numeric(competence == 4),
    very_competent = as.numeric(competence == 5),
    undemocratic_very_incompetent = undemocratic * very_incompetent,
    undemocratic_incompetent = undemocratic * incompetent,
    undemocratic_competent = undemocratic * competent,
    undemocratic_very_competent = undemocratic * very_competent
  )
frederiksen_average_formula <- reformulate(
  frederiksen_average_terms,
  response = "candidate_support"
)
frederiksen_interaction_formula <- reformulate(
  c(frederiksen_average_terms, frederiksen_interaction_terms),
  response = "candidate_support"
)

frederiksen_findings <- bind_rows(lapply(
  frederiksen_samples,
  \(sample_name) {
    sample_data <- if (sample_name == "Pooled") {
      frederiksen_analysis
    } else {
      filter(frederiksen_analysis, country == sample_name)
    }
    bind_rows(
      analyze_spec(
        sample_data,
        frederiksen_average_formula,
        frederiksen_average_terms,
        paste0(
          "Table A1 (",
          sample_name,
          "): ",
          frederiksen_average_labels
        ),
        "Frederiksen (2022)",
        cluster = "respondent_id",
        alpha = frederiksen_alpha,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = frederiksen_eval_n
      ),
      analyze_spec(
        sample_data,
        frederiksen_interaction_formula,
        frederiksen_interaction_terms,
        paste0(
          "Table A2 (",
          sample_name,
          "): ",
          frederiksen_interaction_labels
        ),
        "Frederiksen (2022)",
        cluster = "respondent_id",
        alpha = frederiksen_alpha,
        counterfactual_alphas = counterfactual_alphas,
        eval_n = frederiksen_eval_n
      )
    )
  }
)) |>
  mutate(
    finding_order = match(
      finding,
      unlist(lapply(
        frederiksen_samples,
        \(sample_name) c(
          paste0(
            "Table A1 (",
            sample_name,
            "): ",
            frederiksen_average_labels
          ),
          paste0(
            "Table A2 (",
            sample_name,
            "): ",
            frederiksen_interaction_labels
          )
        )
      ))
    )
  ) |>
  arrange(finding_order) |>
  select(-finding_order)

write_csv(
  frederiksen_findings,
  here("tables", "apsr", "frederiksen.csv")
)
