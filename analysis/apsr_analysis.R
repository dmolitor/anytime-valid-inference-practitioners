suppressPackageStartupMessages({
  library(future.apply)
  library(here)
  library(progressr)
  library(readr)
})

# Master runner for every empirical example in the project. Run this file from
# the project root after the package datasets have been built. Each study runs
# in its own environment and writes its standardized CSV to tables/apsr/.
# No directory creation is performed; the repository directories must exist.

analysis_scripts <- c(
  "clayton.R",           # ✅ verified - GPT
  "martin.R",            # ✅ verified - GPT
  "morse.R",             # ✅ verified - GPT
  "kruks_wisner.R",      # ✅ verified - GPT
  "bagdanov.R",          # ✅ verified - GPT
  "durso.R",             # ✅ verified - GPT
  "tomz.R",              # ✅ verified - GPT
  "heinze.R",            # ✅ verified - GPT
  "tallent.R",           # ✅ verified - GPT
  "ahuja.R",             # ✅ verified - GPT
  "blattman.R",          # ✅ verified - GPT
  "clinton.R",           # ✅ verified - GPT
  "joseph.R",            # ✅ verified - GPT
  "mayne.R",             # ✅ verified - GPT
  "groenendyk.R",        # ✅ verified - GPT
  "schiff.R",            # ✅ verified - GPT
  "anoll.R",             # ✅ verified - GPT
  "caverley.R",          # ✅ verified - GPT
  "blankshain.R",        # ✅ verified - GPT
  "heinzel.R",           # ✅ verified - GPT
  "jung.R",              # ✅ verified - GPT
  "rathbun.R",           # ✅ verified - GPT
  "alarian.R",           # ✅ verified - GPT
  "velez.R",             # ✅ verified
  "badrinathan.R",       # ✅ verified
  "bonilla.R",           # ✅ verified
  "peisakhin.R",         # ✅ verified
  "daur.R",              # ✅ verified
  "goldberg.R",          # ✅ verified
  "eady.R",              # ✅ verified
  "debruin.R",           # ✅ verified
  "perez.R",             # ✅ verified
  "haim.R",              # ✅ verified
  "lobo.R",              # ✅ verified
  "barcelo.R",           # ✅ verified
  "zarate.R",            # ✅ verified
  "kao.R",               # ✅ verified
  "boittin.R",           # ✅ verified
  "noh.R",               # ✅ verified
  "bush.R",              # ✅ verified
  "cooperman.R",         # ✅ verified
  "turnbull_dugarte.R",  # ✅ verified
  "hobolt.R",            # ✅ verified
  "tyler.R",             # ✅ verified
  "smith.R",             # ✅ verified
  "haas.R",              # ✅ verified
  "lee.R",               # ✅ verified
  "kreft.R",             # ✅ verified
  "grewal.R",            # ✅ verified
  "mazumder.R",          # ✅ verified
  "buckley.R",           # ✅ verified
  "masterson.R",         # ✅ verified
  "jimenez.R",           # ✅ verified
  "karpowitz.R",         # ✅ verified
  "ferree.R",            # ✅ verified
  "perez_2023.R",        # ✅ verified
  "hansen.R",            # ✅ verified
  "krishnarajan.R",      # ✅ verified
  "malesky.R",           # ✅ verified
  "goldfien.R",          # ✅ verified
  "rivera_burgos.R",     # ✅ verified
  "findor.R",            # ✅ verified
  "thorson.R",           # ✅ verified
  "nicholson.R",         # ✅ verified
  "touchton.R",          # ✅ verified
  "sheffer.R",           # ✅ verified
  "clayton_2023.R",      # ✅ verified
  "manekin.R",           # ✅ verified
  "carlin.R",            # ✅ verified
  "madsen.R",            # ✅ verified
  "lee_2022.R",          # ✅ verified
  "hager.R",             # ✅ verified
  "blair.R",             # ✅ verified
  "raffler.R",           # ✅ verified
  "boggild.R",           # ✅ verified
  "dinesen.R",           # ✅ verified
  "bansak.R",            # ✅ verified
  "peterson.R",          # ✅ verified
  "williamson.R",        # ✅ verified
  "quek.R",              # ✅ verified
  "collins.R",           # ✅ verified
  "gaikwad.R",           # ✅ verified
  "pereira.R",           # ✅ verified
  "badrinathan_2021.R",  # ✅ verified
  "bakker.R",            # ✅ verified
  "ryan.R",              # ✅ verified
  "simas.R",             # ✅ verified
  "graham.R",            # ✅ verified
  "kalla.R",             # ✅ verified
  "thal.R",              # ✅ verified
  "karim.R",             # ✅ verified
  "peyton.R",            # ✅ verified
  "siegel.R",            # ✅ verified
  "tomz_2020.R",         # ✅ verified
  "bonilla_2020.R",      # ✅ verified
  "haselswerdt.R",       # ✅ verified
  "mutz.R"               # ✅ verified
)

suppressWarnings(suppressMessages({

  plan(multisession)

  with_progress({
    pb <- progressor(along = analysis_scripts)
    future_lapply(
      analysis_scripts,
      function(script) {
        source(
          here("analysis", "apsr", script),
          local = new.env(parent = globalenv()),
          echo = FALSE
        )
        pb()
      },
      future.seed = TRUE
    )
  })

  plan(sequential)

}))

# Confirm that anytime-valid and fixed-sample point estimates are equivalent.
table_paths <- list.files(here("tables", "apsr"), pattern = "[.]csv$", full.names = TRUE)
stopifnot(
  all(
    vapply(
      table_paths,
      function(path) {
        results <- read_csv(path, show_col_types = FALSE)
        isTRUE(all.equal(results$av_final_estimate, results$fixed_estimate, tolerance = 1e-8))
      },
      logical(1)
    )
  )
)
