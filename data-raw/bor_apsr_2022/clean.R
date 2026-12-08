library(dplyr)
library(here)

bor <- readRDS(
  here(
    "data-raw",
    "bor_apsr_2022",
    "B.analysis.data",
    "s5_yougov.rds"
  )
) |>
  transmute(
    respondent_id = as.character(ID),
    online_context = as.numeric(online == "online"),
    public_context = as.numeric(public == "public"),
    message = factor(message),
    offensiveness = as.numeric(offensive),
    inappropriateness = as.numeric(inappropriate),
    rarity = as.numeric(rare)
  )

usethis::use_data(bor, overwrite = TRUE)
