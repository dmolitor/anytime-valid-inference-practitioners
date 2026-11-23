suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(144788)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

controls <- c(
  "age",
  "male",
  "resident",
  "quality_walls",
  "quality_floors",
  "preschool",
  "primary_school",
  "middle_school",
  "employed",
  "population",
  "hub_distance",
  "distance_km",
  "travel_minutes",
  "block"
)

# REVIEW TARGET: all four ComunPaz ITT estimates in Table 1: unresolved and
# violent disputes for residents and leaders. They are -0.027 (0.033), -0.093
# (0.041), 0.001 (0.010), and -0.051 (0.026) in the table's column order. The
# official models use probability weights, block fixed effects, and SEs
# clustered by community; the table marks two-sided p < 0.10 with one star.
blair_findings <- bind_rows(lapply(
  split(blair, blair$leader),
  function(data_group) {
    data_group <- droplevels(data_group)
    group_label <- if (first(data_group$leader) == 1) "Leaders" else "Residents"
    outcome_labels <- c(
      unresolved_dispute = "Any unresolved dispute",
      violent_dispute = "Any violent dispute"
    )
    bind_rows(lapply(
      names(outcome_labels),
      function(outcome) {
        analyze_spec(
          data_group,
          reformulate(c("treatment", controls), outcome),
          "treatment",
          paste(group_label, outcome_labels[[outcome]], sep = ": "),
          "Blair et al. (2022)",
          cluster = "community_id",
          weights = "weight",
          alpha = 0.10,
          counterfactual_alphas = counterfactual_alphas,
          eval_n = 5
        )
      }
    ))
  }
))

write_csv(
  blair_findings,
  here("tables", "apsr", "blair.csv")
)
