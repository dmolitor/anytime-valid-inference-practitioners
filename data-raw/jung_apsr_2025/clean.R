library(dplyr)
library(here)
library(readr)

jung <- read_tsv(
  here("data-raw", "jung_apsr_2025", "tess.tab"),
  show_col_types = FALSE
) |>
  transmute(
    respondent_id = CaseId,
    profile_evaluation = polavg,
    value_disagreement = factor(
      disagree,
      levels = c(0, 1),
      labels = c("Agree", "Disagree")
    ),
    profile_partisanship = factor(
      case_when(
        inparty == 1 ~ "Copartisan",
        outparty == 1 ~ "Outpartisan",
        TRUE ~ "Independent"
      ),
      levels = c("Independent", "Copartisan", "Outpartisan")
    ),
    gender = factor(GENDER_, levels = 1:2, labels = c("Man", "Woman")),
    age = factor(AGE_, levels = 1:5, labels = c("28", "37", "46", "55", "63")),
    ethnicity = factor(
      ETHNICITY_,
      levels = 1:4,
      labels = c("White", "Hispanic", "African-American", "Asian")
    ),
    career = factor(
      CAREER_,
      levels = 1:8,
      labels = c(
        "Hospitality", "Technology", "Small business owner", "Law",
        "Health care", "Education", "Agriculture", "Retail"
      )
    ),
    religion = factor(
      RELIGION_,
      levels = 1:7,
      labels = c(
        "None", "Jewish", "Catholic", "Mainline protestant",
        "Evangelical protestant", "Mormon", "Muslim"
      )
    ),
    education = factor(
      EDUCATION_,
      levels = 1:4,
      labels = c(
        "High school diploma", "Associate degree", "Bachelor degree",
        "Graduate degree"
      )
    ),
    favorite_hobby = factor(
      FAVORITEHOBBY_,
      levels = 1:9,
      labels = c(
        "Music", "Food", "Reading", "Video games", "Travel", "Exercise",
        "Arts and crafts", "Watching sports", "Watching TV"
      )
    )
  )

usethis::use_data(jung, overwrite = TRUE)
