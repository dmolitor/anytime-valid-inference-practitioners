suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(911044)

# REVIEW TARGET: Hypothesis 1's global and two context-specific partisan-
# agreement coefficients in Sections 3.4 and 3.6 (the replication Rmd labels
# these models H1, H11, and H12). All models include outcome fixed effects and
# respondent-clustered SEs. The paper's main standard is two-sided alpha = 0.05.
joseph_alpha <- 0.05

joseph_findings <- bind_rows(
  analyze_spec(
    joseph,
    value ~ agreement + outcome + study,
    "agreement",
    "Global partisan-agreement effect",
    "Joseph et al. (2026)",
    cluster = "respondent_id",
    alpha = joseph_alpha,
    eval_n = 50
  ),
  analyze_spec(
    filter(joseph, study == "Study 1"),
    value ~ agreement + outcome,
    "agreement",
    "Study 1 partisan-agreement effect",
    "Joseph et al. (2026)",
    cluster = "respondent_id",
    alpha = joseph_alpha,
    eval_n = 50
  ),
  analyze_spec(
    filter(joseph, study == "Study 2"),
    value ~ agreement + outcome,
    "agreement",
    "Study 2 partisan-agreement effect",
    "Joseph et al. (2026)",
    cluster = "respondent_id",
    alpha = joseph_alpha,
    eval_n = 50
  )
)

write_csv(joseph_findings, here("tables", "joseph_findings.csv"))
