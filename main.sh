#!/usr/bin/env bash

set -euo pipefail

LOG_FILE="log.txt"

# Send all stdout/stderr to both terminal and log file
exec > >(tee "$LOG_FILE") 2>&1

start_time=$(date +%s)

echo
echo "--------------------------------------------------------------"
echo "Timestamp started: $(date "+%Y-%m-%d %H:%M:%S %Z")"

# Replicate all figures from the main text
echo
echo "---------------------------- analysis/figure1.R -----------------"
Rscript analysis/figure1.R
echo "✔ Done!"

# Replicate analyses for Figures 2, 3, 5, and Table 1

# ----------------------------------------------------------------------------------------------------

## NOTE: This part is what takes the longest.
## If you uncomment the lines below, the simulation results will fully replicate.
## However, we recommend just using the saved intermediate files and this will run much faster.

# echo
# echo "---------------------------- analysis/figure2_simulations.R --"
# Rscript analysis/figure2_simulations.R
# echo "✔ Done!"

# echo
# echo "---------------------------- analysis/apsr_reanalysis.R ------"
# Rscript analysis/apsr_reanalysis.R
# echo "✔ Done!"

# ----------------------------------------------------------------------------------------------------

# Replicate all remaining figures
echo
echo "---------------------------- analysis/figure2.R -----------------"
Rscript analysis/figure2.R
echo "✔ Done!"

echo
echo "---------------------------- analysis/figure3_5.R ---------------"
Rscript analysis/figure3_5.R
echo "✔ Done!"

echo
echo "---------------------------- analysis/figure4.R -----------------"
Rscript analysis/figure4.R
echo "✔ Done!"

echo
echo "---------------------------- analysis/table1.R ------------------"
Rscript analysis/table1.R
echo "✔ Done!"

end_time=$(date +%s)
runtime_minutes=$(awk "BEGIN {printf \"%.2f\", (${end_time} - ${start_time}) / 60}")

echo
echo "--------------------------------------------------------------"
echo "Timestamp results finished: $(date "+%Y-%m-%d %H:%M:%S %Z")"

echo
echo "--------------------------------------------------------------"
echo "Total runtime (minutes): ${runtime_minutes}"