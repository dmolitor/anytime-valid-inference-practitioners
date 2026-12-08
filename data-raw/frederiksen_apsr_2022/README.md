# Frederiksen (APSR, 2022)

Replication archive: <https://doi.org/10.7910/DVN/NGFLRO>. Place the archive
contents in this directory, then run `clean.R`.

The archive's 1.3 GB Stata file contains many unused string columns that
`haven::read_dta()` attempts to allocate even when column selection is used.
The cleaning script therefore asks Python's `pandas` reader to stream only the
five columns required for the primary analysis, then performs all cleaning and
packaging in R.
