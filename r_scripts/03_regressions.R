# =============================================================================
# 03_regressions.R
# Corporate Disclosure, Earnings News, and Stock Price Reaction
# Purpose: Run OLS regressions with robust SE; export clean tables
# =============================================================================
setwd("/home/claude/earnings_project")

library(dplyr)
library(broom)
library(sandwich)
library(lmtest)

cat("=============================================================\n")
cat("  STEP 3 — REGRESSIONS\n")
cat("=============================================================\n\n")

firm_df <- read.csv("data/firm_level.csv", stringsAsFactors = FALSE)

# =============================================================================
# REGRESSION 1
# Dependent   : CAR[0,+1]  (two-day announcement return)
# Independent : eps_surprise, rev_surprise, log(mktcap), n_analysts
# Hypothesis  : Positive EPS surprise → positive CAR; size may dampen reaction
# =============================================================================
cat("─────────────────────────────────────────────────────────────\n")
cat("REGRESSION 1: Determinants of CAR[0,+1]\n")
cat("─────────────────────────────────────────────────────────────\n\n")

model1 <- lm(CAR_01 ~ eps_surprise + rev_surprise + log_mktcap + n_analysts,
             data = firm_df)

# Heteroskedasticity-robust (HC1) standard errors
robust1 <- coeftest(model1, vcov = vcovHC(model1, type = "HC1"))

cat("OLS with HC1 Robust Standard Errors:\n\n")
print(robust1)

# Tidy output
tidy1 <- tidy(robust1) %>%
  mutate(
    significance = case_when(
      p.value < 0.01 ~ "***",
      p.value < 0.05 ~ "**",
      p.value < 0.10 ~ "*",
      TRUE           ~ ""
    ),
    estimate  = round(estimate,  4),
    std.error = round(std.error, 4),
    statistic = round(statistic, 3),
    p.value   = round(p.value,   4)
  )

cat("\nClean coefficient table:\n")
print(tidy1, n = Inf)

# Model diagnostics
r2_1  <- summary(model1)$r.squared
ar2_1 <- summary(model1)$adj.r.squared
cat(sprintf("\nR-squared       : %.4f\n", r2_1))
cat(sprintf("Adj. R-squared  : %.4f\n", ar2_1))
cat(sprintf("N observations  : %d\n",   nobs(model1)))

# F-test
f1 <- waldtest(model1, vcov = vcovHC(model1, type = "HC1"))
cat(sprintf("F-statistic (robust): %.3f  p = %.4f\n",
            f1$F[2], f1$`Pr(>F)`[2]))

# =============================================================================
# REGRESSION 2
# Dependent   : CAR[0,+5]  (post-announcement drift window)
# Independent : eps_surprise, rev_surprise, log_mktcap, n_analysts
# Hypothesis  : PAD is larger for smaller/less-covered firms (info diffusion)
# =============================================================================
cat("\n─────────────────────────────────────────────────────────────\n")
cat("REGRESSION 2: Post-Announcement Drift — CAR[0,+5]\n")
cat("─────────────────────────────────────────────────────────────\n\n")

model2 <- lm(CAR_25 ~ eps_surprise + rev_surprise + log_mktcap + n_analysts,
             data = firm_df)

robust2 <- coeftest(model2, vcov = vcovHC(model2, type = "HC1"))

cat("OLS with HC1 Robust Standard Errors:\n\n")
print(robust2)

tidy2 <- tidy(robust2) %>%
  mutate(
    significance = case_when(
      p.value < 0.01 ~ "***",
      p.value < 0.05 ~ "**",
      p.value < 0.10 ~ "*",
      TRUE           ~ ""
    ),
    estimate  = round(estimate,  4),
    std.error = round(std.error, 4),
    statistic = round(statistic, 3),
    p.value   = round(p.value,   4)
  )

cat("\nClean coefficient table:\n")
print(tidy2, n = Inf)

r2_2  <- summary(model2)$r.squared
ar2_2 <- summary(model2)$adj.r.squared
cat(sprintf("\nR-squared       : %.4f\n", r2_2))
cat(sprintf("Adj. R-squared  : %.4f\n", ar2_2))
cat(sprintf("N observations  : %d\n",   nobs(model2)))

f2 <- waldtest(model2, vcov = vcovHC(model2, type = "HC1"))
cat(sprintf("F-statistic (robust): %.3f  p = %.4f\n",
            f2$F[2], f2$`Pr(>F)`[2]))

# =============================================================================
# BONUS — Compare across windows (coefficient on eps_surprise only)
# =============================================================================
cat("\n─────────────────────────────────────────────────────────────\n")
cat("COEFFICIENT COMPARISON: eps_surprise across windows\n")
cat("─────────────────────────────────────────────────────────────\n\n")

windows <- list(
  "CAR[0]"     = lm(CAR_0  ~ eps_surprise + rev_surprise + log_mktcap + n_analysts, data = firm_df),
  "CAR[0,+1]"  = lm(CAR_01 ~ eps_surprise + rev_surprise + log_mktcap + n_analysts, data = firm_df),
  "CAR[-1,+1]" = lm(CAR_11 ~ eps_surprise + rev_surprise + log_mktcap + n_analysts, data = firm_df),
  "CAR[0,+5]"  = lm(CAR_25 ~ eps_surprise + rev_surprise + log_mktcap + n_analysts, data = firm_df)
)

comparison <- lapply(names(windows), function(nm) {
  m <- windows[[nm]]
  rc <- coeftest(m, vcov = vcovHC(m, "HC1"))
  tibble(
    window    = nm,
    coef_eps  = round(rc["eps_surprise", "Estimate"], 4),
    se_eps    = round(rc["eps_surprise", "Std. Error"], 4),
    t_stat    = round(rc["eps_surprise", "t value"], 3),
    p_value   = round(rc["eps_surprise", "Pr(>|t|)"], 4),
    R2        = round(summary(m)$r.squared, 4),
    adj_R2    = round(summary(m)$adj.r.squared, 4)
  )
}) %>% bind_rows()

cat("EPS Surprise Coefficient — by CAR Window:\n\n")
print(comparison, n = Inf)

# =============================================================================
# Export regression tables to CSV
# =============================================================================
write.csv(tidy1,      "data/reg1_coefs.csv",   row.names = FALSE)
write.csv(tidy2,      "data/reg2_coefs.csv",   row.names = FALSE)
write.csv(comparison, "data/reg_comparison.csv", row.names = FALSE)

cat("\n✓ Saved: data/reg1_coefs.csv\n")
cat("✓ Saved: data/reg2_coefs.csv\n")
cat("✓ Saved: data/reg_comparison.csv\n")
cat("\nStep 3 complete.\n")
