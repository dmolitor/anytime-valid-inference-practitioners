library(dplyr)
library(here)
library(readr)
library(tidyr)
library(usethis)

round1 <- read_tsv(
  here("data-raw", "badrinathan_apsr_2021", "data-round1.tab"),
  show_col_types = FALSE,
  col_types = cols(q18_oth = col_character())
)
round2 <- read_tsv(
  here("data-raw", "badrinathan_apsr_2021", "data-round2.tab"),
  show_col_types = FALSE
)

raw <- inner_join(round1, round2, by = c("Serial No." = "Resp_no"))

false_story <- function(a, b, c) {
  as.numeric(replace_na(a, 0) == 2 | replace_na(b, 0) == 2 | replace_na(c, 0) == 2)
}
true_story <- function(a, b, c) {
  as.numeric(replace_na(a, 0) == 1 | replace_na(b, 0) == 1 | replace_na(c, 0) == 1)
}

false_items <- lapply(1:13, function(i) {
  false_story(
    raw[[paste0("gpa_", i, "a")]],
    raw[[paste0("gpb_", i, "a")]],
    raw[[paste0("gpc_", i, "a")]]
  )
})
true_items <- lapply(14:15, function(i) {
  true_story(
    raw[[paste0("gpa_", i, "a")]],
    raw[[paste0("gpb_", i, "a")]],
    raw[[paste0("gpc_", i, "a")]]
  )
})

# The authors' pooled outcomes omit item 8. Pro-BJP false stories are 2, 3,
# 6, 7, 10, and 12; anti-BJP false stories are 1, 4, 5, 9, 11, and 13.
badrinathan_2021 <- raw |>
  transmute(
    respondent_id = `Serial No.`,
    treatment = as.numeric(p8 %in% c(1, 2)),
    treatment_arm = factor(p8, levels = c(3, 1, 2), labels = c("Control", "Training 1", "Training 2")),
    bjp_supporter = as.numeric(q37 == 1),
    misinformation_accuracy = Reduce(`+`, false_items[-8]) + Reduce(`+`, true_items),
    pro_bjp_false_accuracy = Reduce(`+`, false_items[c(2, 3, 6, 7, 10, 12)]),
    anti_bjp_false_accuracy = Reduce(`+`, false_items[c(1, 4, 5, 9, 11, 13)])
  )

use_data(badrinathan_2021, overwrite = TRUE)
