# =============================================================================
# 01_data_construction.R
# Corporate Disclosure, Earnings News, and Stock Price Reaction
# Reads real data if available (from fetch_data.R), else simulates.
# =============================================================================

library(dplyr)
library(tidyr)
library(lubridate)

setwd("/home/claude/earnings_project")

cat("=============================================================\n")
cat("  STEP 1 - DATA CONSTRUCTION\n")
cat("=============================================================\n\n")

set.seed(42)
WINDOW <- 10

# ---- shared sample metadata -------------------------------------------------
make_sample <- function() {
  data.frame(
    ticker        = c("AAPL","MSFT","GOOGL","AMZN","META","NVDA",
                      "JPM","BAC","GS","JNJ","UNH","PFE",
                      "XOM","CVX","WMT","KO","PG","CAT","BA","NEE"),
    company       = c("Apple","Microsoft","Alphabet","Amazon","Meta","NVIDIA",
                      "JPMorgan","Bank of America","Goldman Sachs",
                      "Johnson & Johnson","UnitedHealth","Pfizer",
                      "ExxonMobil","Chevron","Walmart","Coca-Cola",
                      "Procter & Gamble","Caterpillar","Boeing","NextEra Energy"),
    sector        = c(rep("Technology",6),rep("Financials",3),rep("Healthcare",3),
                      rep("Energy",2),rep("Consumer",3),rep("Industrials",2),"Utilities"),
    earnings_date = as.Date(c(
      "2024-11-01","2024-10-30","2024-10-29","2024-10-31","2024-10-30","2024-11-20",
      "2024-10-11","2024-10-15","2024-10-15","2024-10-15","2024-10-15","2024-10-29",
      "2024-11-01","2024-11-01","2024-11-19","2024-10-23","2024-10-18",
      "2024-10-28","2024-10-23","2024-10-23")),
    eps_surprise  = c( 0.08, 0.12, 0.17, 0.21,-0.05, 0.25,
                       0.14, 0.09, 0.18,-0.03, 0.11,-0.08,
                       0.04,-0.06, 0.10, 0.07, 0.05,-0.04,-0.15, 0.06),
    rev_surprise  = c( 0.03, 0.05, 0.08, 0.09,-0.02, 0.18,
                       0.06, 0.04, 0.07,-0.01, 0.04,-0.05,
                       0.02,-0.03, 0.04, 0.03, 0.02,-0.01,-0.12, 0.03),
    mktcap_bn     = c(3400,3100,2100,2000,1400,3600,620,290,150,
                      380,520,95,480,280,680,270,380,175,100,140),
    n_analysts    = c(45,42,38,40,35,50,30,28,25,22,26,20,
                      24,22,28,20,22,18,16,15),
    stringsAsFactors = FALSE
  )
}

# =============================================================================
# BRANCH A: REAL DATA
# =============================================================================
REAL_DATA <- file.exists("data/prices_raw.csv") &&
             file.exists("data/spy_benchmark.csv")

if (REAL_DATA) {
  cat("Real price data detected - using Yahoo Finance prices.\n\n")

  prices_raw <- read.csv("data/prices_raw.csv",    stringsAsFactors = FALSE)
  spy_raw    <- read.csv("data/spy_benchmark.csv", stringsAsFactors = FALSE)
  sample_df  <- if (file.exists("data/sample_meta.csv"))
                  read.csv("data/sample_meta.csv", stringsAsFactors = FALSE)
                else make_sample()

  prices_raw$date         <- as.Date(prices_raw$date)
  spy_raw$date            <- as.Date(spy_raw$date)
  sample_df$earnings_date <- as.Date(sample_df$earnings_date)

  spy_df <- spy_raw %>%
    arrange(date) %>%
    mutate(mkt_ret = c(NA, diff(log(mkt_close))))

  prices_clean <- prices_raw %>%
    select(ticker, date, close = adj_close, volume) %>%
    filter(!is.na(close), close > 0, date %in% spy_df$date) %>%
    arrange(ticker, date)

  prices_ret <- prices_clean %>%
    group_by(ticker) %>% arrange(date) %>%
    mutate(ret = c(NA, diff(log(close)))) %>%
    ungroup() %>%
    filter(!is.na(ret)) %>%
    left_join(spy_df %>% select(date, mkt_ret), by = "date")

  cat("Building event windows...\n")
  event_list <- lapply(seq_len(nrow(sample_df)), function(i) {
    tk  <- sample_df$ticker[i]
    evt <- sample_df$earnings_date[i]
    tk_p <- prices_ret %>% filter(ticker == tk) %>% arrange(date)
    if (nrow(tk_p) < 5) return(NULL)
    eidx    <- which.min(abs(as.numeric(tk_p$date - evt)))
    i_start <- max(1, eidx - WINDOW)
    i_end   <- min(nrow(tk_p), eidx + WINDOW)
    w <- tk_p[i_start:i_end, ]
    w$rel_day <- (i_start:i_end) - eidx
    w$evt_date_actual <- tk_p$date[eidx]
    cat(sprintf("  %s: %d obs, event=%s\n", tk, nrow(w), as.character(tk_p$date[eidx])))
    w
  })

  prices_long <- bind_rows(event_list)

  car_df <- prices_long %>%
    mutate(AR = ret - mkt_ret) %>%
    group_by(ticker) %>% arrange(rel_day) %>%
    mutate(CAR_cum = cumsum(AR)) %>% ungroup()

  firm_df <- car_df %>%
    group_by(ticker) %>%
    summarise(
      CAR_0  = sum(AR[rel_day == 0],      na.rm = TRUE),
      CAR_01 = sum(AR[rel_day %in% 0:1],  na.rm = TRUE),
      CAR_11 = sum(AR[rel_day %in% -1:1], na.rm = TRUE),
      CAR_25 = sum(AR[rel_day %in% 0:5],  na.rm = TRUE),
      n_obs  = n(), .groups = "drop"
    ) %>%
    left_join(sample_df, by = "ticker") %>%
    mutate(surprise_positive = eps_surprise > 0,
           log_mktcap = log(mktcap_bn),
           surprise_sq = eps_surprise^2)

} else {
  # =============================================================================
  # BRANCH B: SIMULATED DATA
  # =============================================================================
  cat("Real data not found - using SIMULATED prices.\n")
  cat("Run fetch_data.R first for real Yahoo Finance data.\n\n")

  sample_df <- make_sample()
  days      <- -WINDOW:WINDOW

  simulate_prices <- function(ticker_sym, eps_surp, base_price = 100) {
    n        <- length(days)
    vol      <- 0.012
    mkt_ret  <- rnorm(n, 0.0003, vol * 0.7)
    idio_ret <- rnorm(n, 0, vol * 0.8)
    d_ret    <- mkt_ret + idio_ret
    ej       <- which(days == 0)
    d_ret[ej] <- d_ret[ej] + eps_surp * 0.10 + rnorm(1, 0, 0.02)
    data.frame(ticker  = ticker_sym,
               rel_day = days,
               close   = base_price * cumprod(1 + d_ret),
               ret     = d_ret,
               mkt_ret = mkt_ret)
  }

  prices_long <- do.call(rbind, lapply(seq_len(nrow(sample_df)), function(i)
    simulate_prices(sample_df$ticker[i], sample_df$eps_surprise[i],
                    base_price = round(runif(1, 80, 500), 2))))

  prices_long <- merge(prices_long,
                       sample_df[, c("ticker","earnings_date")], by = "ticker")

  car_df <- prices_long %>%
    mutate(AR = ret - mkt_ret) %>%
    group_by(ticker) %>% arrange(rel_day) %>%
    mutate(CAR_cum = cumsum(AR)) %>% ungroup()

  firm_df <- car_df %>%
    group_by(ticker) %>%
    summarise(
      CAR_0  = sum(AR[rel_day == 0],      na.rm = TRUE),
      CAR_01 = sum(AR[rel_day %in% 0:1],  na.rm = TRUE),
      CAR_11 = sum(AR[rel_day %in% -1:1], na.rm = TRUE),
      CAR_25 = sum(AR[rel_day %in% 0:5],  na.rm = TRUE),
      n_obs  = n(), .groups = "drop"
    ) %>%
    left_join(sample_df, by = "ticker") %>%
    mutate(surprise_positive = eps_surprise > 0,
           log_mktcap = log(mktcap_bn),
           surprise_sq = eps_surprise^2)
}

# =============================================================================
# QUALITY CHECKS (both branches)
# =============================================================================
cat(sprintf("\nSample size       : %d firms, %d sectors\n",
            nrow(firm_df), n_distinct(firm_df$sector)))
cat(sprintf("Price panel rows  : %d\n", nrow(prices_long)))
cat(sprintf("Missing in firm_df: %d\n", sum(is.na(firm_df))))

sd_c <- sd(firm_df$CAR_0, na.rm = TRUE)
mn_c <- mean(firm_df$CAR_0, na.rm = TRUE)
outs <- firm_df %>% filter(abs(CAR_0 - mn_c) > 3 * sd_c)
cat(sprintf("Outliers (3SD)    : %d\n", nrow(outs)))

cat("\nCAR[0] summary:\n"); print(summary(firm_df$CAR_0))
cat(sprintf("\nMean CAR[0]    : %+.4f\n", mean(firm_df$CAR_0)))
cat(sprintf("Mean CAR[0,+1] : %+.4f\n", mean(firm_df$CAR_01)))
cat(sprintf("Mean CAR[-1,+1]: %+.4f\n", mean(firm_df$CAR_11)))
cat(sprintf("Pct positive surprise: %.0f%%\n",
            100 * mean(firm_df$surprise_positive, na.rm = TRUE)))

# =============================================================================
# SAVE
# =============================================================================
write.csv(firm_df,     "data/firm_level.csv",   row.names = FALSE)
write.csv(prices_long, "data/prices_panel.csv", row.names = FALSE)
write.csv(car_df,      "data/car_panel.csv",    row.names = FALSE)
if (!REAL_DATA) write.csv(sample_df, "data/sample_meta.csv", row.names = FALSE)

cat("\nSaved: data/firm_level.csv\n")
cat("Saved: data/prices_panel.csv\n")
cat("Saved: data/car_panel.csv\n")
cat("\nStep 1 complete.\n")
