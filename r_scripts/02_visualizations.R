# =============================================================================
# 02_visualizations.R
# Corporate Disclosure, Earnings News, and Stock Price Reaction
# Purpose: Produce all publication-quality exploratory and event-study plots
# =============================================================================
setwd("/home/claude/earnings_project")

library(ggplot2)
library(dplyr)
library(tidyr)
library(scales)

cat("=============================================================\n")
cat("  STEP 2 — VISUALIZATIONS\n")
cat("=============================================================\n\n")

# Load data
firm_df    <- read.csv("data/firm_level.csv",  stringsAsFactors = FALSE)
car_df     <- read.csv("data/car_panel.csv",   stringsAsFactors = FALSE)
prices_raw <- read.csv("data/prices_panel.csv",stringsAsFactors = FALSE)

firm_df$earnings_date <- as.Date(firm_df$earnings_date)

# ── Shared theme ──────────────────────────────────────────────────────────────
theme_earnings <- function() {
  theme_minimal(base_size = 12) +
  theme(
    plot.title       = element_text(face = "bold", size = 14, hjust = 0),
    plot.subtitle    = element_text(color = "grey40", size = 10, hjust = 0),
    plot.caption     = element_text(color = "grey50", size = 8),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(color = "grey92"),
    panel.background = element_rect(fill = "#FAFAFA", color = NA),
    plot.background  = element_rect(fill = "white",   color = NA),
    legend.position  = "bottom",
    legend.key.size  = unit(0.4, "cm"),
    strip.text       = element_text(face = "bold", size = 10),
    axis.title       = element_text(size = 10, color = "grey30"),
    axis.text        = element_text(size = 9,  color = "grey40")
  )
}

BLUE   <- "#2563EB"
RED    <- "#DC2626"
GREEN  <- "#16A34A"
ORANGE <- "#D97706"
PURPLE <- "#7C3AED"
SECTOR_COLORS <- c(
  "Technology"  = BLUE,
  "Financials"  = GREEN,
  "Healthcare"  = ORANGE,
  "Energy"      = "#0891B2",
  "Consumer"    = PURPLE,
  "Industrials" = RED,
  "Utilities"   = "#64748B"
)

# =============================================================================
# PLOT 1 — EPS Surprise Distribution (bar chart by firm)
# =============================================================================
p1 <- firm_df %>%
  arrange(eps_surprise) %>%
  mutate(ticker = factor(ticker, levels = ticker),
         direction = ifelse(eps_surprise >= 0, "Beat", "Miss")) %>%
  ggplot(aes(x = ticker, y = eps_surprise * 100, fill = direction)) +
  geom_col(width = 0.7, alpha = 0.9) +
  geom_hline(yintercept = 0, linewidth = 0.5, color = "grey40") +
  scale_fill_manual(values = c("Beat" = BLUE, "Miss" = RED),
                    name = "Earnings Outcome") +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title    = "EPS Surprise by Firm",
    subtitle = "Standardized surprise = (Actual – Consensus) / |Consensus|",
    x        = NULL, y = "EPS Surprise (%)",
    caption  = "Sample: 20 large-cap S&P 500 firms, Q3–Q4 2024"
  ) +
  theme_earnings() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1, size = 8))

ggsave("plots/01_eps_surprise_bar.png", p1, width = 10, height = 5, dpi = 150)
cat("✓ Plot 1: EPS Surprise Distribution\n")

# =============================================================================
# PLOT 2 — CAR[0] vs EPS Surprise (scatter with regression line)
# =============================================================================
p2 <- firm_df %>%
  mutate(direction = ifelse(eps_surprise >= 0, "Beat", "Miss")) %>%
  ggplot(aes(x = eps_surprise * 100, y = CAR_0 * 100)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey60", linewidth = 0.6) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey60", linewidth = 0.6) +
  geom_smooth(method = "lm", se = TRUE, color = BLUE, fill = "#DBEAFE",
              linewidth = 1, alpha = 0.25) +
  geom_point(aes(color = sector, shape = direction), size = 3.5, alpha = 0.9) +
  geom_text(aes(label = ticker), size = 2.5, vjust = -0.9, color = "grey30") +
  scale_color_manual(values = SECTOR_COLORS, name = "Sector") +
  scale_shape_manual(values = c("Beat" = 19, "Miss" = 17), name = "Outcome") +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Earnings-Day Abnormal Return vs. EPS Surprise",
    subtitle = "Each point = one firm. OLS fit with 95% CI.",
    x = "EPS Surprise (%)", y = "CAR[0] — Earnings Day Return (%)",
    caption = "CAR = Actual Return − Market Return on earnings announcement day"
  ) +
  theme_earnings() +
  guides(color = guide_legend(nrow = 2))

ggsave("plots/02_car0_vs_eps_scatter.png", p2, width = 9, height = 6.5, dpi = 150)
cat("✓ Plot 2: CAR[0] vs EPS Surprise Scatter\n")

# =============================================================================
# PLOT 3 — Average CAR Path: [-10, +10] by surprise direction
# =============================================================================
avg_path <- car_df %>%
  left_join(select(firm_df, ticker, eps_surprise), by = "ticker") %>%
  mutate(direction = ifelse(eps_surprise > 0, "Positive Surprise (Beat)", "Negative Surprise (Miss)")) %>%
  group_by(rel_day, direction) %>%
  summarise(mean_CAR = mean(CAR_cum, na.rm = TRUE),
            se_CAR   = sd(CAR_cum, na.rm = TRUE) / sqrt(n()),
            .groups = "drop")

p3 <- avg_path %>%
  ggplot(aes(x = rel_day, y = mean_CAR * 100, color = direction, fill = direction)) +
  geom_ribbon(aes(ymin = (mean_CAR - 1.96 * se_CAR) * 100,
                  ymax = (mean_CAR + 1.96 * se_CAR) * 100),
              alpha = 0.12, color = NA) +
  geom_line(linewidth = 1.2, alpha = 0.9) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey40", linewidth = 0.8) +
  annotate("text", x = 0.3, y = max(avg_path$mean_CAR * 100) * 0.85,
           label = "Earnings\nAnnouncement", size = 3, color = "grey40", hjust = 0) +
  scale_color_manual(values = c("Positive Surprise (Beat)" = BLUE,
                                "Negative Surprise (Miss)" = RED), name = NULL) +
  scale_fill_manual(values  = c("Positive Surprise (Beat)" = BLUE,
                                "Negative Surprise (Miss)" = RED), name = NULL) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Cumulative Abnormal Return Path Around Earnings",
    subtitle = "Average CAR ± 95% CI  |  Event window: day −10 to +10",
    x = "Days Relative to Earnings Announcement",
    y = "Cumulative Abnormal Return (%)",
    caption = "Positive = beat consensus; Negative = missed consensus"
  ) +
  theme_earnings()

ggsave("plots/03_car_path.png", p3, width = 9, height = 5.5, dpi = 150)
cat("✓ Plot 3: Average CAR Path\n")

# =============================================================================
# PLOT 4 — CAR by Sector (boxplot)
# =============================================================================
p4 <- firm_df %>%
  ggplot(aes(x = reorder(sector, CAR_11), y = CAR_11 * 100, fill = sector)) +
  geom_boxplot(alpha = 0.75, outlier.shape = 21, outlier.fill = "white",
               outlier.color = "grey40", width = 0.5) +
  geom_jitter(aes(color = sector), width = 0.15, size = 2.5, alpha = 0.8) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey40") +
  scale_fill_manual(values  = SECTOR_COLORS, guide = "none") +
  scale_color_manual(values = SECTOR_COLORS, guide = "none") +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  coord_flip() +
  labs(
    title    = "Three-Day CAR Distribution by Sector",
    subtitle = "CAR[−1, +1]: three-day window centered on earnings date",
    x = NULL, y = "CAR[−1, +1] (%)",
    caption = "Dots represent individual firms within each sector"
  ) +
  theme_earnings()

ggsave("plots/04_car_by_sector.png", p4, width = 8, height = 5, dpi = 150)
cat("✓ Plot 4: CAR by Sector Boxplot\n")

# =============================================================================
# PLOT 5 — Surprise vs CAR across multiple windows (panel)
# =============================================================================
windows_long <- firm_df %>%
  select(ticker, sector, eps_surprise, CAR_0, CAR_01, CAR_11, CAR_25) %>%
  pivot_longer(cols = c(CAR_0, CAR_01, CAR_11, CAR_25),
               names_to = "window", values_to = "CAR") %>%
  mutate(window = recode(window,
    CAR_0  = "CAR[0] — Day 0 only",
    CAR_01 = "CAR[0,+1] — Days 0–1",
    CAR_11 = "CAR[−1,+1] — Days −1 to +1",
    CAR_25 = "CAR[0,+5] — Post-Announcement Drift"
  ))

p5 <- windows_long %>%
  ggplot(aes(x = eps_surprise * 100, y = CAR * 100, color = sector)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey70") +
  geom_vline(xintercept = 0, linetype = "dashed", color = "grey70") +
  geom_smooth(method = "lm", se = FALSE, color = "grey30",
              linewidth = 0.8, linetype = "solid", aes(group = 1)) +
  geom_point(size = 2.5, alpha = 0.85) +
  scale_color_manual(values = SECTOR_COLORS, name = "Sector") +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  scale_y_continuous(labels = function(x) paste0(x, "%")) +
  facet_wrap(~window, ncol = 2, scales = "free_y") +
  labs(
    title    = "EPS Surprise vs. CAR — Multiple Event Windows",
    subtitle = "OLS trend line shown in each panel",
    x = "EPS Surprise (%)", y = "Cumulative Abnormal Return (%)",
    caption = "Post-announcement drift (PAD) window tests for delayed price incorporation"
  ) +
  theme_earnings() +
  theme(legend.position = "bottom") +
  guides(color = guide_legend(nrow = 2))

ggsave("plots/05_multi_window_panel.png", p5, width = 10, height = 8, dpi = 150)
cat("✓ Plot 5: Multi-Window Panel\n")

# =============================================================================
# PLOT 6 — Correlation heatmap of key variables
# =============================================================================
cor_vars <- firm_df %>%
  select(
    `EPS Surprise`   = eps_surprise,
    `Rev Surprise`   = rev_surprise,
    `CAR[0]`         = CAR_0,
    `CAR[0,+1]`      = CAR_01,
    `CAR[-1,+1]`     = CAR_11,
    `Log Mkt Cap`    = log_mktcap,
    `Analyst Count`  = n_analysts
  )

cor_mat <- cor(cor_vars, use = "complete.obs")
cor_long <- as.data.frame(as.table(cor_mat)) %>%
  rename(Var1 = Var1, Var2 = Var2, corr = Freq)

p6 <- cor_long %>%
  ggplot(aes(x = Var1, y = Var2, fill = corr)) +
  geom_tile(color = "white", linewidth = 0.5) +
  geom_text(aes(label = sprintf("%.2f", corr)), size = 3.2,
            color = ifelse(abs(cor_long$corr) > 0.5, "white", "grey20")) +
  scale_fill_gradient2(low = RED, mid = "white", high = BLUE,
                       midpoint = 0, limits = c(-1, 1),
                       name = "Pearson r") +
  scale_x_discrete(position = "top") +
  labs(
    title    = "Correlation Matrix — Key Study Variables",
    subtitle = "Pearson correlations across 20 firm-events",
    x = NULL, y = NULL,
    caption = "Values ≥ |0.5| shown in white text for contrast"
  ) +
  theme_earnings() +
  theme(
    axis.text.x  = element_text(angle = 30, hjust = 0, size = 9),
    axis.text.y  = element_text(size = 9),
    panel.grid   = element_blank(),
    legend.position = "right"
  ) +
  coord_fixed()

ggsave("plots/06_correlation_heatmap.png", p6, width = 8, height = 7, dpi = 150)
cat("✓ Plot 6: Correlation Heatmap\n")

cat("\nAll 6 plots saved to plots/\n")
cat("Step 2 complete.\n")
