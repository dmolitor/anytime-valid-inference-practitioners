library(dplyr)
library(here)
library(readr)

debruin <- read_tsv(
  here("data-raw", "debruin_apsr_2025", "DeBruinetal_Cleaned_Data.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = Respondent_ID,
    judged_worse = Peor,
    negativity = Negativo,
    goods = factor(
      Goods,
      levels = c("Very few", "Medicine", "Roads", "Dispute resolution")
    ),
    rules = factor(
      Rules,
      levels = c("No consideration", "Reflect local traditions", "Consults with local leaders")
    ),
    support = factor(
      Support,
      levels = c("Few people", "Community members", "Friends and family")
    ),
    punishment = factor(Punishment, levels = c("Lots of violence", "Little violence")),
    ideology = factor(Ideology, levels = c("No position", "Left-wing", "Right-wing"))
  )

usethis::use_data(debruin, overwrite = TRUE)
