# =============================================================================
# run_all.R  — Master script: runs all three steps in order
# =============================================================================
cat("\n╔══════════════════════════════════════════════════════════╗\n")
cat("║  EARNINGS EVENT STUDY — FULL PIPELINE                   ║\n")
cat("╚══════════════════════════════════════════════════════════╝\n\n")

setwd("/home/claude/earnings_project")

source("r_scripts/01_data_construction.R")
source("r_scripts/02_visualizations.R")
source("r_scripts/03_regressions.R")

cat("\n\n╔══════════════════════════════════════════════════════════╗\n")
cat("║  ALL STEPS COMPLETE                                      ║\n")
cat("╚══════════════════════════════════════════════════════════╝\n")
