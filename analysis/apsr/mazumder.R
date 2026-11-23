suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(605837)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)

# REVIEW TARGET: all 20 corporate-governance AMCEs in main-text Figure 3: the
# five corporate-governance rows in each of its four outcome panels. The exact
# regression output is in the corresponding corporate-governance rows of the
# supplemental Figure 3 model table. The figure displays 90% CIs, so alpha=.10;
# standard errors are clustered by respondent exactly as in the authors' code.
mazumder_attributes <- names(mazumder)[startsWith(names(mazumder), "cje_")]
mazumder_outcomes <- c("work_binary", "power_binary", "responsibility_binary", "complaints_binary")
mazumder_outcome_labels <- c("Prefer to work", "More power", "More responsibilities", "Better handle complaints")
mazumder_terms <- c(
  "cje_corporate_govPrivately owned by one individual",
  "cje_corporate_govPublicly owned by shareholders",
  "cje_corporate_govWorkers are shareholders",
  "cje_corporate_govWorkers elect their managers",
  "cje_corporate_govWorkers sit on the corporate board"
)

mazumder_findings <- bind_rows(lapply(seq_along(mazumder_outcomes), \(i) analyze_spec(
  mazumder,
  reformulate(mazumder_attributes, mazumder_outcomes[[i]]),
  mazumder_terms,
  paste(mazumder_outcome_labels[[i]], sub("cje_corporate_gov", "", mazumder_terms), sep = ": "),
  "Mazumder and Yan (2024)",
  cluster = "respondent_id",
  alpha = 0.10,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = 25
)))

write_csv(mazumder_findings, here("tables", "apsr", "mazumder.csv"))
