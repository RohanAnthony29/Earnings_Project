# Corporate Disclosure, Earnings News, and Stock Price Reaction

An event-study analysis of earnings announcement effects on stock prices — **20 large-cap S&P 500 firms, Q3–Q4 2024** — conducted entirely in **R**.

---

## Quick Start

### Option A — Real Yahoo Finance data (recommended)

```r
# 1. Install packages (once)
install.packages(c("quantmod","ggplot2","dplyr","tidyr",
                   "lubridate","broom","scales","sandwich","lmtest"))

# 2. Fetch all real price data (~2 min, requires internet)
source("fetch_data.R")

# 3. Run full analysis pipeline
source("run_all.R")
```

### Option B — No internet (simulated prices)

```r
# Skip fetch_data.R — pipeline auto-detects missing data
# and falls back to statistically realistic simulation.
source("run_all.R")
```

---

## Project Structure

```
earnings_event_study/
├── fetch_data.R               ← Downloads real prices from Yahoo Finance
├── run_all.R                  ← Master script
├── r_scripts/
│   ├── 01_data_construction.R ← Cleans prices, computes CARs, QC
│   ├── 02_visualizations.R    ← 6 ggplot2 figures
│   └── 03_regressions.R       ← OLS regressions with HC1 robust SEs
├── memo/
│   ├── build_memo.js          ← Generates Word memo (requires node)
│   └── research_memo.docx     ← Final research memo
├── data/                      ← CSVs (auto-generated)
└── plots/                     ← 6 PNG figures (auto-generated)
```

---

## Methodology

**Sample:** 20 S&P 500 firms, 7 sectors, Q3–Q4 2024 earnings dates  
**Prices:** Adjusted close via Yahoo Finance; benchmark = SPY  
**Returns:** Daily log returns; AR = R_it − R_SPY,t (market model)  
**CAR windows:** Day 0, [0,+1], [−1,+1], [0,+5]

**Regression:**
```
CAR_i[w] = α + β₁·EPSSurprise + β₂·RevSurprise + β₃·log(MktCap) + β₄·Analysts + ε
```
All SE: HC1 heteroskedasticity-robust

---

## Pushing to GitHub

```bash
git init
git add .
git commit -m "Initial commit: earnings event study"
git remote add origin https://github.com/YOUR_USERNAME/earnings-event-study.git
git push -u origin main
```

---

## References

Ball & Brown (1968) · Bernard & Thomas (1989) · Fama (1970)  
Hong, Lim & Stein (2000) · MacKinlay (1997)
