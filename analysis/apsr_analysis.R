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
  "ahuja.R",             # ✅ verified
  "alarian.R",           # ✅ verified
  "anoll.R",             # ✅ verified
  "badrinathan_2021.R",  # ✅ verified
  "badrinathan.R",       # ✅ verified
  "bagdanov.R",          # ✅ verified
  "bakker.R",            # ✅ verified
  "bansak.R",            # ✅ verified
  "barcelo.R",           # ✅ verified
  "blair.R",             # ✅ verified
  "blankshain.R",        # ✅ verified
  "blattman.R",          # ✅ verified
  "boggild.R",           # ✅ verified
  "boittin.R",           # ✅ verified
  "bonilla_2020.R",      # ✅ verified
  "bonilla.R",           # ✅ verified
  "bor.R",               # ✅ verified
  "buckley.R",           # ✅ verified
  "bush.R",              # ✅ verified
  "carlin.R",            # ✅ verified
  "caverley.R",          # ✅ verified
  "clayton_2023.R",      # ✅ verified
  "clayton.R",           # ✅ verified
  "clinton.R",           # ✅ verified
  "collins.R",           # ✅ verified
  "cooperman.R",         # ✅ verified
  "daur.R",              # ✅ verified
  "debruin.R",           # ✅ verified
  "dinesen.R",           # ✅ verified
  "durso.R",             # ✅ verified
  "eady.R",              # ✅ verified
  "ferree.R",            # ✅ verified
  "findor.R",            # ✅ verified
  "frederiksen.R",       # ✅ verified
  "gaikwad.R",           # ✅ verified
  "goldberg.R",          # ✅ verified
  "goldfien.R",          # ✅ verified
  "graham.R",            # ✅ verified
  "grewal.R",            # ✅ verified
  "groenendyk.R",        # ✅ verified
  "haas.R",              # ✅ verified
  "hager.R",             # ✅ verified
  "haim.R",              # ✅ verified
  "hansen.R",            # ✅ verified
  "haselswerdt.R",       # ✅ verified
  "heinze.R",            # ✅ verified
  "heinzel.R",           # ✅ verified
  "hobolt.R",            # ✅ verified
  "jimenez.R",           # ✅ verified
  "joseph.R",            # ✅ verified
  "jung.R",              # ✅ verified
  "kalla.R",             # ✅ verified
  "kao.R",               # ✅ verified
  "karim.R",             # ✅ verified
  "karpowitz.R",         # ✅ verified
  "kreft.R",             # ✅ verified
  "krishnarajan.R",      # ✅ verified
  "kruks_wisner.R",      # ✅ verified
  "lee_2022.R",          # ✅ verified
  "lee.R",               # ✅ verified
  "lobo.R",              # ✅ verified
  "madsen.R",            # ✅ verified
  "malesky.R",           # ✅ verified
  "manekin.R",           # ✅ verified
  "martin.R",            # ✅ verified
  "masterson.R",         # ✅ verified
  "mayne.R",             # ✅ verified
  "mazumder.R",          # ✅ verified
  "morse.R",             # ✅ verified
  "mullin.R",            # ✅ verified
  "mutz.R",              # ✅ verified
  "nicholson.R",         # ✅ verified
  "noh.R",               # ✅ verified
  "peisakhin.R",         # ✅ verified
  "pereira.R",           # ✅ verified
  "perez_2023.R",        # ✅ verified
  "perez.R",             # ✅ verified
  "peterson.R",          # ✅ verified
  "peyton.R",            # ✅ verified
  "quek.R",              # ✅ verified
  "raffler.R",           # ✅ verified
  "rathbun.R",           # ✅ verified
  "rivera_burgos.R",     # ✅ verified
  "ryan.R",              # ✅ verified
  "schiff.R",            # ✅ verified
  "sheffer.R",           # ✅ verified
  "siegel.R",            # ✅ verified
  "simas.R",             # ✅ verified
  "smith.R",             # ✅ verified
  "sorelle.R",           # ✅ verified
  "tallent.R",           # ✅ verified
  "thal.R",              # ✅ verified
  "thorson.R",           # ✅ verified
  "tomz_2020.R",         # ✅ verified
  "tomz.R",              # ✅ verified
  "touchton.R",          # ✅ verified
  "turnbull_dugarte.R",  # ✅ verified
  "tyler.R",             # ✅ verified
  "velez.R",             # ✅ verified
  "williamson.R",        # ✅ verified
  "zarate.R"             # ✅ verified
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
