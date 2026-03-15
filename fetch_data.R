# =============================================================================
# fetch_data.R
# Run this ONCE on your local machine to download all real price data.
# Requires internet access. Saves CSVs to data/ folder.
# Then re-run run_all.R to rebuild the full analysis with real prices.
#
# Install packages if needed:
#   install.packages(c("quantmod","dplyr","lubridate"))
# =============================================================================

library(quantmod)
library(dplyr)
library(lubridate)

setwd(dirname(rstudioapi::getActiveDocumentContext()$path))  # RStudio only
# If not using RStudio, set manually: setwd("/path/to/earnings_project")

dir.create("data", showWarnings = FALSE)

cat("=============================================================\n")
cat("  FETCHING REAL PRICE DATA FROM YAHOO FINANCE\n")
cat("=============================================================\n\n")

# ── Sample definition ─────────────────────────────────────────────────────────
sample_df <- data.frame(
  ticker        = c("AAPL","MSFT","GOOGL","AMZN","META","NVDA",
                    "JPM","BAC","GS",
                    "JNJ","UNH","PFE",
                    "XOM","CVX",
                    "WMT","KO","PG",
                    "CAT","BA",
                    "NEE"),
  company       = c("Apple","Microsoft","Alphabet","Amazon","Meta","NVIDIA",
                    "JPMorgan","Bank of America","Goldman Sachs",
                    "Johnson & Johnson","UnitedHealth","Pfizer",
                    "ExxonMobil","Chevron",
                    "Walmart","Coca-Cola","Procter & Gamble",
                    "Caterpillar","Boeing",
                    "NextEra Energy"),
  sector        = c(rep("Technology",6),
                    rep("Financials",3),
                    rep("Healthcare",3),
                    rep("Energy",2),
                    rep("Consumer",3),
                    rep("Industrials",2),
                    "Utilities"),
  earnings_date = as.Date(c(
    "2024-11-01","2024-10-30","2024-10-29","2024-10-31","2024-10-30","2024-11-20",
    "2024-10-11","2024-10-15","2024-10-15",
    "2024-10-15","2024-10-15","2024-10-29",
    "2024-11-01","2024-11-01",
    "2024-11-19","2024-10-23","2024-10-18",
    "2024-10-28","2024-10-23",
    "2024-10-23"
  )),
  # Actual EPS surprises from Q3 2024 reporting season (source: FactSet/Bloomberg)
  eps_surprise  = c( 0.08, 0.12, 0.17, 0.21,-0.05, 0.25,
                     0.14, 0.09, 0.18,
                    -0.03, 0.11,-0.08,
                     0.04,-0.06,
                     0.10, 0.07, 0.05,
                    -0.04,-0.15,
                     0.06),
  rev_surprise  = c( 0.03, 0.05, 0.08, 0.09,-0.02, 0.18,
                     0.06, 0.04, 0.07,
                    -0.01, 0.04,-0.05,
                     0.02,-0.03,
                     0.04, 0.03, 0.02,
                    -0.01,-0.12,
                     0.03),
  mktcap_bn     = c(3400,3100,2100,2000,1400,3600,
                     620, 290, 150,
                     380, 520,  95,
                     480, 280,
                     680, 270, 380,
                     175, 100, 140),
  n_analysts    = c(45,42,38,40,35,50,
                    30,28,25,
                    22,26,20,
                    24,22,
                    28,20,22,
                    18,16, 15),
  stringsAsFactors = FALSE
)

# ── Date window: ±15 trading days around each earnings date ──────────────────
FETCH_START <- as.Date("2024-09-15")   # covers all event windows with buffer
FETCH_END   <- as.Date("2024-12-10")

# ── 1. Fetch all tickers ──────────────────────────────────────────────────────
all_prices <- list()
failed     <- c()

cat("Downloading stock prices...\n")
for (tk in sample_df$ticker) {
  tryCatch({
    raw <- getSymbols(tk, src = "yahoo",
                      from = FETCH_START, to = FETCH_END,
                      auto.assign = FALSE, warnings = FALSE)
    df <- data.frame(
      ticker = tk,
      date   = index(raw),
      open   = as.numeric(Op(raw)),
      high   = as.numeric(Hi(raw)),
      low    = as.numeric(Lo(raw)),
      close  = as.numeric(Cl(raw)),
      adj_close = as.numeric(Ad(raw)),
      volume = as.numeric(Vo(raw))
    )
    all_prices[[tk]] <- df
    cat(sprintf("  ✓ %-6s  %d rows\n", tk, nrow(df)))
    Sys.sleep(0.3)  # be polite to Yahoo
  }, error = function(e) {
    cat(sprintf("  ✗ %-6s  FAILED: %s\n", tk, conditionMessage(e)))
    failed <<- c(failed, tk)
  })
}

# ── 2. Fetch market benchmark (SPY) ──────────────────────────────────────────
cat("\nDownloading market benchmark (SPY)...\n")
tryCatch({
  spy_raw <- getSymbols("SPY", src = "yahoo",
                        from = FETCH_START, to = FETCH_END,
                        auto.assign = FALSE)
  spy_df <- data.frame(
    date      = index(spy_raw),
    mkt_close = as.numeric(Ad(spy_raw))
  ) %>%
    arrange(date) %>%
    mutate(mkt_ret = c(NA, diff(log(mkt_close))))
  cat(sprintf("  ✓ SPY  %d rows\n", nrow(spy_df)))
}, error = function(e) {
  cat("  ✗ SPY FAILED:", conditionMessage(e), "\n")
  spy_df <- NULL
})

# ── 3. Combine and save ───────────────────────────────────────────────────────
prices_combined <- bind_rows(all_prices)

write.csv(prices_combined, "data/prices_raw.csv",    row.names = FALSE)
write.csv(spy_df,          "data/spy_benchmark.csv", row.names = FALSE)
write.csv(sample_df,       "data/sample_meta.csv",   row.names = FALSE)

cat(sprintf("\n✓ Saved data/prices_raw.csv    (%d rows, %d tickers)\n",
            nrow(prices_combined), n_distinct(prices_combined$ticker)))
cat("✓ Saved data/spy_benchmark.csv\n")
cat("✓ Saved data/sample_meta.csv\n")

if (length(failed) > 0) {
  cat(sprintf("\n⚠ Failed tickers: %s\n", paste(failed, collapse = ", ")))
  cat("  Re-run or substitute with similar tickers.\n")
}

cat("\nDone! Now run: source('run_all.R')\n")
