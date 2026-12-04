suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(599571)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
blankshain_eval_n <- 50

# REVIEW TARGET: Appendix Table 1A, which supplies the estimates used in Figure 1.
# The published confidence intervals imply two-sided alpha = 0.05.
blankshain_terms <- c(
  paste0("event", 2:5), paste0("actor", 2:4), "intervention2", "armed2"
)
blankshain_labels <- c(
  paste("Event", 2:5), paste("Actor", 2:4), "Intervention", "Armed actor"
)
blankshain_outcomes <- c(
  approval = "Approval", warmth = "Warmth", legitimacy = "Legitimacy",
  appropriateness = "Appropriateness", effectiveness = "Effectiveness",
  confidence = "Confidence"
)

blankshain_findings <- bind_rows(lapply(
  names(blankshain_outcomes),
  \(outcome) analyze_spec(
    blankshain,
    reformulate(c("event", "actor", "intervention", "armed"), outcome),
    blankshain_terms,
    paste(blankshain_outcomes[[outcome]], blankshain_labels, sep = ": "),
    "Blankshain et al. (2025)",
    cluster = "respondent_id",
    alpha = 0.05,
    counterfactual_alphas = counterfactual_alphas,
    eval_n = blankshain_eval_n
  )
))

write_csv(blankshain_findings, here("tables", "apsr", "blankshain.csv"))
