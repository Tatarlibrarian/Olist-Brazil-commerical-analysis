# End-to-End E-Commerce Behavior Analysis Pipeline

[![Python](https://img.shields.io/badge/Python-3.x-blue)](https://www.python.org/)
[![R](https://img.shields.io/badge/R-4.x-276DC3)](https://www.r-project.org/)
[![License](https://img.shields.io/badge/License-MIT-green)](LICENSE)

## Overview

This project applies a four-module data science pipeline to the [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (~100K orders, 9 relational tables, 2016–2018). Starting from raw, noisy CSV files, it progresses through systematic data cleaning, power-law concentration analysis, purchase funnel and survival modelling, and customer segmentation — culminating in actionable geographic market-entry recommendations.

> **Core narrative:** Real-world data science is as much about cleaning and questioning data as it is about modelling.

## Business Context

A brand entering an unfamiliar market cannot rely on assumptions: it must understand who buys, from whom, and where delivery succeeds or fails before allocating resources. This pipeline translates raw transactional data into a prioritised market-entry strategy, identifying which seller tiers to partner with, which customer segments to acquire, and which geographic regions are operationally ready to support growth.

## Dataset

- **Source:** [Olist Brazilian E-Commerce Public Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Size:** ~100K orders, 9 relational tables
- **Time period:** 2016–2018

## Project Structure

```
├── README.md
├── main.tex                          ← LaTeX report source
├── Final_Report.md                   ← Markdown report
├── data/
│   ├── olist_orders_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_customers_dataset.csv
│   ├── olist_sellers_dataset.csv
│   ├── olist_products_dataset.csv
│   ├── olist_geolocation_dataset.csv
│   └── product_category_name_translation.csv
├── notebooks/                        ← All outputs visible on GitHub (rendered .ipynb)
│   ├── 01_data_cleaning.ipynb
│   ├── 02_pareto_analysis.ipynb
│   ├── 03_funnel_survival.ipynb
│   └── 04_customer_segmentation.ipynb
├── r_visuals/
│   ├── lorenz_curve.R
│   └── survival_curve.R
└── outputs/
    ├── seller_lorenz_data.csv        ← data for lorenz_curve.R
    ├── survival_data.csv             ← data for survival_curve.R
    ├── brazil_states.geojson
    ├── fig1_missing_heatmap.png
    ├── fig2_city_normalisation.png
    ├── fig3_missingness_by_state.png
    ├── fig4_mnar_map.png
    ├── fig5_lorenz_python.png
    ├── fig6_repeat_buyers.png
    ├── fig7_funnel_plotly.png
    ├── fig8_waterfall.png
    ├── fig9_km_python.png
    ├── fig10_forest_plot.png
    ├── fig11_scree.png
    ├── fig12_elbow_silhouette.png
    ├── fig13_pca_clusters.png
    ├── fig14_choropleth.png
    ├── lorenz_curve.png              ← R/ggplot2 publication-quality
    └── survival_curve.png            ← R/survminer publication-quality
```

> **Note:** `olist_cleaned.csv` (the master dataset produced by Module 1, ~99K rows) is excluded from the repository. Run `01_data_cleaning.ipynb` to regenerate it. All intermediate outputs visible in the notebooks are sufficient to demonstrate the pipeline's results.

## Modules

### Module 1: Data Cleaning & Geographic Standardisation
- **Key finding:** Missing delivery dates are Missing Not At Random (MNAR) — point-biserial r > 0 (p < 0.001), confirming that undelivered orders cluster in geographically remote regions with longer estimated shipping distances.
- **Techniques:** Unicode NFKD normalisation · reverse geocoding (reverse_geocoder) · Haversine distance estimation · MNAR statistical proof (point-biserial correlation) · Wilson confidence intervals

### Module 2: Pareto & Seller Analysis
- **Key finding:** The top ~10% of sellers generate ~60% of GMV (Gini ≈ 0.65), yet top-tier sellers show no meaningful quality premium in review scores — indicating that scale and service quality are decoupled on this platform.
- **Techniques:** Lorenz curve · Gini coefficient · GMV quantile tier profiling · repeat-purchase analysis (< 5% of customers return)

### Module 3: Funnel & Survival Analysis
- **Key finding:** Delivery is the dominant drop-off risk — boleto (bank slip) payment orders take statistically longer to deliver than credit card orders (log-rank p < 0.001), and several northern states show 30-day delivery success rates significantly below the national average.
- **Techniques:** 5-stage funnel reconstruction · Plotly tapered funnel · Kaplan-Meier survival curves (lifelines) · multivariate log-rank test · forest plot with Wilson CI

### Module 4: Customer Segmentation
- **Key finding:** K-means (k=4) identifies four behavioural archetypes — High-Value Repeat Buyers, Price-Sensitive One-Time Buyers, Category Explorers, and Passive Buyers — with SP/RJ dominated by all clusters while northern states skew heavily toward the price-sensitive segment.
- **Techniques:** Feature engineering (7 RFM-adjacent features) · StandardScaler + PCA · elbow + silhouette selection · K-means clustering · geopandas choropleth mapping

## Tech Stack

Python 3.x | pandas | numpy | scipy | lifelines | scikit-learn | plotly | geopandas | reverse_geocoder | matplotlib | seaborn | R | ggplot2 | survminer | survival

## How to Run

### Prerequisites

```bash
pip install pandas numpy scipy matplotlib seaborn plotly scikit-learn lifelines geopandas reverse_geocoder requests
```

For R visuals (R 4.x required):

```r
install.packages(c("ggplot2", "scales", "survival", "survminer", "dplyr"))
```

### Execution Order

Run notebooks sequentially — each module depends on the output of the previous:

```bash
jupyter notebook notebooks/01_data_cleaning.ipynb    # produces outputs/olist_cleaned.csv
jupyter notebook notebooks/02_pareto_analysis.ipynb  # produces outputs/seller_lorenz_data.csv
jupyter notebook notebooks/03_funnel_survival.ipynb  # produces outputs/survival_data.csv
jupyter notebook notebooks/04_customer_segmentation.ipynb
```

After running Modules 2 and 3, generate R plots:

```bash
Rscript r_visuals/lorenz_curve.R
Rscript r_visuals/survival_curve.R
```

### Notes

- `reverse_geocoder` is optional in Module 1 — the notebook degrades gracefully if not installed
- `geopandas` requires GDAL; on Windows install via `conda install geopandas` or use the [conda-forge wheels](https://geopandas.org/en/stable/getting_started/install.html)
- Plotly figure saving (`fig.write_image`) requires `pip install kaleido`

## Full Report

The compiled PDF report is available on the [Releases page](https://github.com/Tatarlibrarian/Olist-Brazil-commerical-analysis/releases). Source files: `main.tex` (LaTeX) and `Final_Report.md` (Markdown).

---

## Resume Bullet Points

```
End-to-End E-Commerce Behavior Analysis Pipeline
Python, R | Olist Brazilian E-Commerce Dataset (100K+ orders) | 2026

• Built multi-stage data cleaning pipeline handling geographic label noise
  via reverse geocoding; identified non-random missingness in delivery data
  correlated with shipping distance (point-biserial r, p < 0.001)

• Applied Pareto/Lorenz analysis to seller GMV distribution; found top 10%
  of sellers generate ~60% of revenue with no corresponding quality premium
  — informing partner selection strategy for market entry

• Reconstructed 5-stage purchase funnel from raw event data; applied
  Kaplan-Meier survival analysis stratified by payment method, confirming
  statistically significant delivery time differences via log-rank test

• Segmented 90K+ customers into 4 behavioral archetypes via PCA + K-means;
  mapped cluster distribution to Brazilian states via choropleth to
  prioritize regional market entry sequence
```
