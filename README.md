# anytime-valid-inference-practitioners

<!-- badges: start -->
[![Launch RStudio Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/dmolitor/anytime-valid-inference-practitioners/main?urlpath=rstudio)
<!-- badges: end -->

Replication package for \<insert paper title here\> (Molitor, Lundberg, Gold; 2027).

## APSR reanalysis corpus

For an overview of all APSR papers between 2020-2026, experiments that we re-analyze in an
anytime-valid manner, and reasoning on experiments that we _do NOT_ re-analyze, please see `apsr.md`:

- ❌ Papers that do not involve an experiment (the majority of papers)
- ❓ Papers that involve an experiment, but we do not re-analyze (for reasons described in the paper)
- ✅ Papers that involve an experiment and we re-analyze

## APSR experiment datasets as an R package

This repository contains the data from each of the 101 APSR studies reanalyzed
in \<insert paper title here\>. To install the package and access these 101
datasets, run:
```r
# install.packages("remotes")
remotes::install_github("dmolitor/anytime-valid-inference-practitioners")
```