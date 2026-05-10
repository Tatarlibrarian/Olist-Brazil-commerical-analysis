# End-to-End E-Commerce Behavior Analysis Pipeline
### Olist Brazilian E-Commerce Dataset | 2026

---

## 1. Introduction

### 1.1 Project Background
A brand entering an unfamiliar market cannot rely on assumptions: it must understand who buys, from whom, and where delivery succeeds or fails before allocating resources. This project explores the dynamics of the Brazilian e-commerce market using the Olist dataset to derive actionable insights regarding seller dynamics, delivery logistics, and customer behavior. 

### 1.2 Research Questions
- How is revenue distributed among sellers, and do top sellers offer better service?
- What are the major drop-off points in the customer purchase funnel?
- How does the payment method or geographic location impact delivery times and success rates?
- What distinct behavioral profiles exist among the platform's customers?

### 1.3 Dataset Overview
- **Source:** Olist Brazilian E-Commerce Public Dataset (Kaggle)
- **Size:** ~100K orders across 9 relational tables
- **Time period:** 2016–2018

### 1.4 Report Structure
This report is divided into four modules: Data Quality & Geographic Standardisation, Pareto & Seller Analysis, Purchase Funnel & Survival Analysis, and Customer Segmentation & Geographic Mapping, culminating in integrated business recommendations.

---

## 2. Data Architecture & Methodology

### 2.1 Relational Schema
The dataset consists of multiple relational tables: orders, items, payments, reviews, customers, sellers, products, and geolocation data. These are linked via unique keys like `order_id`, `customer_id`, and `seller_id`.

### 2.2 Analytical Pipeline Overview
1. **Module 1**: Data cleaning, standardizing messy geographic text inputs, and identifying patterns in missing delivery records.
2. **Module 2**: Seller revenue concentration analysis (Lorenz curve) and tier-based profiling.
3. **Module 3**: Funnel reconstruction and Kaplan-Meier survival analysis on delivery times.
4. **Module 4**: K-means clustering over PCA-reduced features to segment buyers, followed by geographic mapping.

### 2.3 Tools & Libraries
- **Python**: pandas, numpy, scipy, scikit-learn, lifelines, plotly, geopandas, matplotlib, seaborn
- **R**: ggplot2, survival, survminer, scales, dplyr

---

## 3. Module 1: Data Quality & Geographic Standardisation

### 3.1 Data Quality Audit
Raw datasets were screened for null values. While most identifiers were complete, `order_delivered_customer_date` and review comments showed significant missingness. A missing heatmap (see `fig1_missing_heatmap.png`) was generated to inspect null patterns across orders.

![Missing Heatmap](outputs/fig1_missing_heatmap.png)

### 3.2 Geographic Label Standardisation
Raw user-entered city labels contained noisy variations and different encodings.
- **Unicode Normalisation:** Standardised via NFKD normalisation.
- **Reverse Geocoding:** Mapped exact coordinates to authoritative city/state names (where available).

![City Normalisation](outputs/fig2_city_normalisation.png)

### 3.3 Missing Not At Random (MNAR) Analysis
#### Hypothesis & Findings
We suspected missing delivery dates were Missing Not At Random (MNAR). Using Haversine distance estimation, a point-biserial correlation confirmed (p < 0.001) that undelivered orders cluster in remote regions with longer estimated shipping distances.

#### Geographic Distribution of Missing Data
Analysis utilizing Wilson confidence intervals identified states with delivery date missingness significantly different from the overall average. Northern states generally showed higher failure rates.

![Missingness By State](outputs/fig3_missingness_by_state.png)
![MNAR Map](outputs/fig4_mnar_map.png)

---

## 4. Module 2: Pareto & Seller Analysis

### 4.1 Seller GMV Concentration
We calculated the cumulative share of Gross Merchandise Value (GMV) by cumulative percentage of sellers. The resulting Lorenz curve yielded a Gini coefficient of approximately `0.65`. The top ~10% of sellers generate ~60% of total GMV, confirming a strong Pareto-like concentration.

![Lorenz Curve (R)](outputs/lorenz_curve.png)
*(Note: Python version available as `fig5_lorenz_python.png`)*

### 4.2 Seller Tier Profiling
Despite generating the lion's share of revenue, top-tier sellers showed no meaningful "quality premium" in review scores compared to mid-tier or long-tail sellers. Scale and service quality are essentially decoupled on this platform.

### 4.3 Buyer Repeat Purchase Analysis
Less than 5% of customers made a repeat purchase, rendering the platform heavily skewed toward acquisition rather than retention.

![Repeat Buyers](outputs/fig6_repeat_buyers.png)

---

## 5. Module 3: Purchase Funnel & Survival Analysis

### 5.1 Funnel Reconstruction
The end-to-end purchase lifecycle was modeled as a 5-stage funnel. 

![Funnel Plotly](outputs/fig7_funnel_plotly.png)
![Waterfall](outputs/fig8_waterfall.png)

Delivery represents the dominant drop-off risk, with notable abandonment or failure happening post-approval.

### 5.2 Kaplan-Meier Survival Analysis
Using 'delivery to customer' as the event and 'order approval to event' as the duration, we fitted Kaplan-Meier curves. 
- **Finding:** Orders paid via 'boleto' (bank slip) take statistically longer to deliver than credit card orders (confirmed via multivariate log-rank test, p < 0.001).

![Survival Curve (R)](outputs/survival_curve.png)
*(Note: Python version available as `fig9_km_python.png`)*

### 5.3 Regional Delivery Performance
A forest plot mapping 30-day delivery success rates across states (with Wilson CIs) demonstrated that northern states suffer from success rates significantly below the national average.

![Forest Plot](outputs/fig10_forest_plot.png)

---

## 6. Module 4: Customer Segmentation & Geographic Mapping

### 6.1 Dimensionality Reduction (PCA)
Based on 7 engineered RFM-adjacent features, data was scaled and fed into PCA. A scree plot identified the optimal number of components to retain.

![Scree Plot](outputs/fig11_scree.png)

### 6.2 K-Means Clustering
Using elbow and silhouette score methods, k=4 was selected as the optimal cluster count. We identified four behavioral archetypes:
1. High-Value Repeat Buyers
2. Price-Sensitive One-Time Buyers
3. Category Explorers
4. Passive Buyers

![Elbow Silhouette](outputs/fig12_elbow_silhouette.png)
![PCA Clusters](outputs/fig13_pca_clusters.png)

### 6.3 Geographic Distribution
A choropleth map was rendered indicating the dominant behavioral segment by Brazilian state. States like SP/RJ show a diverse mix dominated by typical buyers, while northern remote states skew heavily toward the price-sensitive segment—suggesting regionally differentiated pricing or operational strategies are necessary.

![Choropleth Map](outputs/fig14_choropleth.png)

---

## 7. Integrated Findings & Recommendations

### 7.1 Partner Selection
Focus partnership integration on the top 10%-15% tier of sellers capable of driving volume, but enforce strict Service Level Agreements (SLAs)—as scale currently guarantees volume, not quality.

### 7.2 Channel Strategy
Incentivize Credit Card payments over Boleto, as Boletos systematically delay dispatch and fulfillment, increasing customer friction and the risk of drop-off.

### 7.3 Geographic Sequencing
Prioritize market entry and localization efforts in the Southeast and South (SP, RJ, MG) where infrastructure is mature, delivery success rates are robust, and customer density is highest. Avoid heavy un-subsidized entry in the North until logistics networks stabilize.

---

## 8. Conclusion
Combining geospatial analytics, survival modeling, and unsupervised machine learning, this pipeline highlights that scaling in Brazilian e-commerce is highly dependent on surmounting logistical barriers. The outputs—cleansed datasets and actionable visualizations—serve as a strategic blueprint for prioritizing investments, sellers, and markets.