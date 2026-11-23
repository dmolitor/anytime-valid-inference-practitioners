library(dplyr)
library(here)
library(readr)
library(usethis)

strip_qualtrics_quotes <- function(x) {
  ifelse(
    startsWith(x, "\"") & endsWith(x, "\""),
    substr(x, 2, nchar(x) - 1),
    x
  )
}

goldfien_columns <- c(
  "Consent", "Attention_Check_Q", "ResponseId",
  paste0("Task_", 1:5, "_Q"),
  unlist(lapply(1:5, \(task) paste0("vignette", task, "_para", 1:5)))
)

raw_goldfien <- read_tsv(
  here("data-raw", "goldfien_apsr_2023", "mainstudy_data.tab"),
  quote = "",
  col_types = cols(.default = col_character()),
  show_col_types = FALSE
) |>
  select(all_of(goldfien_columns)) |>
  mutate(across(everything(), strip_qualtrics_quotes)) |>
  slice(-(1:2)) |>
  filter(
    Consent == "Yes",
    Attention_Check_Q == "A maritime trade route"
  )

read_task <- function(task) {
  paragraphs <- raw_goldfien[paste0("vignette", task, "_para", 1:5)]
  text <- do.call(paste, c(paragraphs, sep = " "))
  response <- raw_goldfien[[paste0("Task_", task, "_Q")]]

  resolve_numeric <- recode(
    response,
    "Very unlikely" = 1,
    "Unlikely" = 2,
    "Somewhat unlikely" = 3,
    "Somewhat likely" = 4,
    "Likely" = 5,
    "Very likely" = 6,
    .default = NA_real_
  )

  tibble(
    respondent_id = factor(raw_goldfien$ResponseId),
    resolve = resolve_numeric,
    resolve_binary = as.numeric(resolve_numeric >= 4),
    coup = as.numeric(grepl("came to power after killing", text, fixed = TRUE)),
    repressed_protest = as.numeric(grepl("use violent repression", text, fixed = TRUE)),
    proceeded_speech = as.numeric(grepl("proceeded", text, fixed = TRUE)),
    refused_compromise = as.numeric(grepl("refused to make concessions", text, fixed = TRUE)),
    fought_crisis = as.numeric(grepl("did not make territorial concessions", text, fixed = TRUE))
  )
}

goldfien <- bind_rows(lapply(1:5, read_task))

use_data(goldfien, overwrite = TRUE)
