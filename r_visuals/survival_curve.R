# ── survival_curve.R ──────────────────────────────────────────────────────────
# Publication-quality Kaplan-Meier survival curve using survminer
# Run after 03_funnel_survival.ipynb has saved outputs/survival_data.csv
#
# Required packages:
#   install.packages(c("survival", "survminer", "ggplot2", "dplyr"))

library(survival)
library(survminer)
library(ggplot2)
library(dplyr)

# ── 1. Load data ──────────────────────────────────────────────────────────────
output_dir   <- "../outputs"
surv_path    <- file.path(output_dir, "survival_data.csv")

if (!file.exists(surv_path)) {
  stop("survival_data.csv not found. Run 03_funnel_survival.ipynb first.")
}

surv_df <- read.csv(surv_path)
# Expected columns: duration, event, payment_type

# Keep the 4 main payment types and valid durations
valid_types <- c("credit_card", "boleto", "voucher", "debit_card")
surv_df <- surv_df %>%
  filter(payment_type %in% valid_types, duration >= 0) %>%
  mutate(payment_type = factor(payment_type, levels = valid_types))

cat("Survival data loaded:", nrow(surv_df), "rows\n")
cat("Event rate:", round(mean(surv_df$event), 3), "\n")
cat("Payment type counts:\n")
print(table(surv_df$payment_type))

# ── 2. Fit survival object ────────────────────────────────────────────────────
surv_obj <- Surv(time = surv_df$duration, event = surv_df$event)
fit      <- survfit(surv_obj ~ payment_type, data = surv_df)

# Log-rank test for group differences
lr_test  <- survdiff(surv_obj ~ payment_type, data = surv_df)
p_val    <- 1 - pchisq(lr_test$chisq, df = length(unique(surv_df$payment_type)) - 1)
cat(sprintf("\nLog-rank test: chi-sq = %.2f, p = %.2e\n", lr_test$chisq, p_val))

# ── 3. Plot with survminer ────────────────────────────────────────────────────
palette_km <- c(
  credit_card = "#2171b5",
  boleto      = "#d62728",
  voucher     = "#31a354",
  debit_card  = "#e6550d"
)

p <- ggsurvplot(
  fit,
  data            = surv_df,
  # Default is the KM survival curve: P(not yet delivered) vs time
  conf.int        = TRUE,
  conf.int.alpha  = 0.15,
  pval            = TRUE,
  pval.size       = 4,
  pval.coord      = c(45, 0.15),
  risk.table      = FALSE,
  palette         = unname(palette_km[valid_types]),
  legend.labs     = valid_types,
  legend.title    = "Payment Method",
  xlim            = c(0, 60),
  xlab            = "Days from Order Placed",
  ylab            = "Probability of NOT Yet Delivered",
  title           = "Kaplan–Meier: Time-to-Delivery by Payment Method",
  ggtheme         = theme_minimal(base_size = 13),
  surv.median.line = "hv",          # show median delivery day lines
  tables.theme    = theme_cleantable()
)

# Fine-tune title
p$plot <- p$plot +
  theme(
    plot.title  = element_text(face = "bold", size = 14),
    legend.position = "right"
  )

# ── 4. Save ───────────────────────────────────────────────────────────────────
out_path <- file.path(output_dir, "survival_curve.png")
ggsave(
  filename = out_path,
  plot     = p$plot,
  width    = 10,
  height   = 6,
  dpi      = 300,
  units    = "in",
  bg       = "white"
)
message("Saved: ", out_path)
