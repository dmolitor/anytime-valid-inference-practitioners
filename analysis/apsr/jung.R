suppressPackageStartupMessages({
  library(broom)
  library(devtools)
  library(dplyr)
  library(fixest)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})
set.seed(830962)
counterfactual_alphas <- 10^seq(
  log10(0.00001),
  log10(0.1),
  length.out = 400
)
jung_eval_n <- 25

# REVIEW TARGET: every AMCE plotted in Figure 3. Verify the numerical estimates
# against Supplementary Table D7, "Main Effect of Value Disagreement." The
# conjoint regression includes value disagreement and every randomized profile
# attribute; uncertainty is clustered by respondent. The paper uses two-sided
# alpha = 0.05.
jung_terms <- c(
  "value_disagreementDisagree",
  "profile_partisanshipCopartisan",
  "profile_partisanshipOutpartisan",
  "genderWoman",
  paste0("age", c("37", "46", "55", "63")),
  paste0("ethnicity", c("Hispanic", "African-American", "Asian")),
  paste0("career", c(
    "Technology", "Small business owner", "Law", "Health care", "Education",
    "Agriculture", "Retail"
  )),
  paste0("religion", c(
    "Jewish", "Catholic", "Mainline protestant", "Evangelical protestant",
    "Mormon", "Muslim"
  )),
  paste0("education", c(
    "Associate degree", "Bachelor degree", "Graduate degree"
  )),
  paste0("favorite_hobby", c(
    "Food", "Reading", "Video games", "Travel", "Exercise",
    "Arts and crafts", "Watching sports", "Watching TV"
  ))
)
jung_labels <- c(
  "Values: Disagree (reference: Agree)",
  "Partisanship: Copartisan (reference: Independent)",
  "Partisanship: Outpartisan (reference: Independent)",
  "Gender: Woman (reference: Man)",
  paste0("Age: ", c("37", "46", "55", "63"), " (reference: 28)"),
  paste0(
    "Ethnicity: ", c("Hispanic", "African-American", "Asian"),
    " (reference: White)"
  ),
  paste0(
    "Career: ",
    c(
      "Technology", "Small business owner", "Law", "Health care", "Education",
      "Agriculture", "Retail"
    ),
    " (reference: Hospitality)"
  ),
  paste0(
    "Religion: ",
    c(
      "Jewish", "Catholic", "Mainline protestant", "Evangelical protestant",
      "Mormon", "Muslim"
    ),
    " (reference: None)"
  ),
  paste0(
    "Education: ",
    c("Associate degree", "Bachelor degree", "Graduate degree"),
    " (reference: High school diploma)"
  ),
  paste0(
    "Hobby: ",
    c(
      "Food", "Reading", "Video games", "Travel", "Exercise",
      "Arts and crafts", "Watching sports", "Watching TV"
    ),
    " (reference: Music)"
  )
)

jung_findings <- analyze_spec(
  jung,
  profile_evaluation ~ value_disagreement + profile_partisanship + gender +
    age + ethnicity + career + religion + education + favorite_hobby,
  jung_terms,
  paste0("Figure 3: ", jung_labels),
  "Jung and Clifford (2025)",
  cluster = "respondent_id",
  alpha = 0.05,
  counterfactual_alphas = counterfactual_alphas,
  eval_n = jung_eval_n
)

write_csv(jung_findings, here("tables", "apsr", "jung.csv"))
