suppressPackageStartupMessages({
  library(here)
})

# Master runner for every empirical example in the project. Run this file from
# the project root after the package datasets have been built. Each study runs
# in its own environment and writes its standardized findings CSV to tables/.
# No directory creation is performed; the repository directories must exist.

reanalysis_scripts <- c(
  # "guess_reanalysis.R",
  # "campos_reanalysis.R",
  # "voelkel_reanalysis.R",
  "clayton_reanalysis.R",
  "martin_reanalysis.R",
  "morse_reanalysis.R",
  "kruks_wisner_reanalysis.R",
  "bagdanov_reanalysis.R",
  "durso_reanalysis.R",
  "tomz_reanalysis.R",
  "amar_reanalysis.R",
  "heinze_reanalysis.R",
  "tallent_reanalysis.R",
  "ahuja_reanalysis.R",
  "blattman_reanalysis.R",
  "clinton_reanalysis.R",
  "joseph_reanalysis.R",
  "mayne_reanalysis.R"
)

suppressWarnings(suppressMessages({

  for (script in reanalysis_scripts) {
    cat("Running ", script, "\n")
    source(
      here("analysis", script),
      local = new.env(parent = globalenv()),
      echo = FALSE
    )
  }

}))
