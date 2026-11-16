suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(934590)

# REVIEW TARGET: Figure 6, "Demographic dominance increases authority." The
# paper estimates separate unadjusted models for male and Maratha/dominant-caste
# leader cues. Reported 95% CIs imply two-sided alpha = 0.05.
heinze_alpha <- 0.05

heinze_findings <- bind_rows(
  analyze_spec(
    heinze, authority ~ male_leader, "male_leader",
    "Male leader cue on authority", "Heinze et al. (2026)",
    alpha = heinze_alpha, eval_n = 50
  ),
  analyze_spec(
    heinze, authority ~ dominant_caste, "dominant_caste",
    "Dominant-caste leader cue on authority", "Heinze et al. (2026)",
    alpha = heinze_alpha, eval_n = 50
  )
)

write_csv(heinze_findings, here("tables", "heinze_findings.csv"))
