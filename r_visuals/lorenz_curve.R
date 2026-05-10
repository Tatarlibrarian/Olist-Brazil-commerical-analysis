# ── lorenz_curve.R ────────────────────────────────────────────────────────────
# Publication-quality Lorenz curve for seller GMV distribution
# Run after 02_pareto_analysis.ipynb has saved outputs/seller_lorenz_data.csv
#
# Required packages:
#   install.packages(c("ggplot2", "scales", "ggtext"))

library(ggplot2)
library(scales)

# ── 1. Load data ──────────────────────────────────────────────────────────────
# Adjust path if running from a different working directory
output_dir  <- "../outputs"
lorenz_path <- file.path(output_dir, "seller_lorenz_data.csv")

if (!file.exists(lorenz_path)) {
  stop("seller_lorenz_data.csv not found. Run 02_pareto_analysis.ipynb first.")
}

lorenz <- read.csv(lorenz_path)
# Expected columns: cum_seller_share, cum_gmv_share

# ── 2. Compute Gini coefficient (1 - 2 * AUC under Lorenz curve) ──────────────
auc_lorenz <- sum(diff(lorenz$cum_seller_share) *
                  (head(lorenz$cum_gmv_share, -1) + tail(lorenz$cum_gmv_share, -1)) / 2)
gini <- round(1 - 2 * auc_lorenz, 3)

# ── 3. Identify the 60% GMV threshold point ───────────────────────────────────
idx_60    <- which(lorenz$cum_gmv_share >= 0.60)[1]
x_60      <- lorenz$cum_seller_share[idx_60]
label_60  <- sprintf("Top %.0f%% of sellers\n= 60%% of GMV", x_60 * 100)

# ── 4. Build plot ─────────────────────────────────────────────────────────────
p <- ggplot(lorenz, aes(x = cum_seller_share, y = cum_gmv_share)) +

  # Shaded area between equality line and Lorenz curve
  geom_ribbon(
    aes(ymin = cum_seller_share, ymax = cum_gmv_share),
    fill = "#2171b5", alpha = 0.12
  ) +

  # Line of perfect equality
  geom_abline(slope = 1, intercept = 0,
              colour = "#555555", linetype = "dashed", linewidth = 0.8) +

  # Lorenz curve
  geom_line(colour = "#2171b5", linewidth = 1.4) +

  # Threshold reference lines
  geom_vline(xintercept = x_60, colour = "#d62728", linetype = "dotted", linewidth = 0.8) +
  geom_hline(yintercept = 0.60, colour = "#d62728", linetype = "dotted", linewidth = 0.8) +
  geom_point(aes(x = x_60, y = 0.60),
             colour = "#d62728", size = 3) +

  # Annotation arrow + label
  annotate(
    "segment",
    x = x_60 + 0.08, y = 0.42,
    xend = x_60 + 0.01, yend = 0.60,
    arrow = arrow(length = unit(0.2, "cm"), type = "closed"),
    colour = "#d62728"
  ) +
  annotate(
    "text",
    x = x_60 + 0.09, y = 0.39,
    label = label_60,
    hjust = 0, vjust = 1, size = 3.5, colour = "#d62728"
  ) +

  # Gini annotation in top-left
  annotate(
    "text",
    x = 0.02, y = 0.97,
    label = sprintf("Gini coefficient = %s", gini),
    hjust = 0, vjust = 1, size = 4, colour = "#2171b5", fontface = "bold"
  ) +

  # Axes and labels
  scale_x_continuous(labels = percent_format(), expand = c(0.01, 0.01)) +
  scale_y_continuous(labels = percent_format(), expand = c(0.01, 0.01)) +
  labs(
    title    = "Seller GMV Lorenz Curve",
    subtitle = "Brazilian E-Commerce platform (Olist, 2016–2018)",
    x        = "Cumulative share of sellers (sorted by GMV descending)",
    y        = "Cumulative share of GMV"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    plot.title    = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(colour = "#666666", size = 11),
    panel.grid.minor = element_blank(),
    axis.line     = element_line(colour = "#aaaaaa"),
    plot.margin   = margin(16, 20, 12, 12)
  )

# ── 5. Save ───────────────────────────────────────────────────────────────────
out_path <- file.path(output_dir, "lorenz_curve.png")
ggsave(out_path, plot = p, width = 7, height = 6, dpi = 300, units = "in")
message("Saved: ", out_path)
print(p)
