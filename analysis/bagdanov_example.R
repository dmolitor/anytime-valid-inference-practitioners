suppressPackageStartupMessages({
  library(devtools)
  library(dplyr)
  library(ggplot2)
  library(here)
  library(readr)
  suppressMessages({ load_all() })
})

set.seed(577541)

# Print the regression output for the three treatment GSIs ----------------------------

bagdanov_regression <- read_csv(
  here("tables", "apsr", "bagdanov.csv"),
  show_col_types = FALSE
)

cat("Bagdanov (2026) regression results:\n")
print(
  bagdanov_regression |>
    select(finding, fixed_estimate, fixed_std_error, fixed_p_value) |>
    arrange(desc(fixed_estimate)) |>
    rename_with(.fn = \(x) gsub("fixed_", "", x))
)

# Figure 2 ----------------------------------------------------------------------------

# Reproduce the three conjoint estimates from Figure 4 and Supplementary Table 3.
bagdanov_terms <- c(
  "attributeAttends the municipal community center weekly for Hebrew lessons",
  "attributeVotes in every municipal election",
  "attributeHas no problem calling the Israeli police to come solve problems"
)
bagdanov_labels <- c(
  "Attending community-center for Hebrew lessons",
  "Voting in municipal elections",
  "Contacting police to solve neighborhood problems"
)

# Randomize respondent arrival order while keeping each respondent's conjoint
# tasks together, matching the primary reanalysis.
respondent_order <- sample(unique(bagdanov$respondent_id))
bagdanov_df <- bagdanov |>
  arrange(match(respondent_id, respondent_order))

# Construct 95% confidence sequences, evaluating every 50 respondents.
bagdanov_results <- av_reanalyze(
  legitimacy ~ attribute + name + age + occupation + neighborhood,
  data = bagdanov_df,
  treat_column = bagdanov_terms,
  cluster = "respondent_id",
  alpha = 0.05,
  eval_n = 50
) |>
  mutate(
    finding = recode_factor(
      term,
      !!!setNames(bagdanov_labels, bagdanov_terms)
    )
  )

attr(bagdanov_results, "group") <- "finding"

bagdanov_plot <- plot(bagdanov_results)
bagdanov_plot$layers[[4]] <- NULL

bagdanov_plot <- bagdanov_plot +
  geom_text(
    aes(
      x = first_stat_sig + 0.07 * full_n,
      y = Inf,
      label = "Detected at",
      hjust = 0
    ),
    vjust = 2.5,
    size = 3,
    na.rm = TRUE
  ) +
  geom_text(
    aes(
      x = first_stat_sig + 0.07 * full_n,
      y = Inf,
      label = paste0(
        "N = ", first_stat_sig, " / ", full_n,
        " (", round(100 * first_stat_sig / full_n), "%)"
      ),
      hjust = 0
    ),
    vjust = 4.5,
    size = 3,
    na.rm = TRUE
  ) +
  facet_wrap(~finding, ncol = 3, labeller = label_wrap_gen(width = 30)) +
  geom_hline(yintercept = 0, linetype = "dotted") +
  labs(x = "Sample size", y = "Treatment effect") +
  coord_cartesian(ylim = c(-11, 4)) +
  scale_color_manual(values = c("#3a86ff", "#fb5607", "#ffbe0b")) +
  scale_fill_manual(values = c("#3a86ff", "#fb5607", "#ffbe0b")) +
  theme(strip.text = element_text(lineheight = 0.9))

ggsave(
  here::here("figures", "bagdanov_example.png"),
  plot = bagdanov_plot,
  width = 7,
  height = 3,
  dpi = 500
)
