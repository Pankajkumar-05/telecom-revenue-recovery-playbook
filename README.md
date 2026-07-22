# 📡 Telecom Churn + CLV — Revenue Recovery Playbook

> **"₹10.08 Cr at Churn Risk — A Data-Driven Retention Strategy with 213% ROI"**

---

## 🏆 Project Scores
| Dimension | Score |
|---|---|
| Resume Value | 9 / 10 |
| Interview Value | 10 / 10 |
| ATS Value | 10 / 10 |

---

## 📋 Project Summary

A telecom company serving **7,043 customers** is losing **27.1% annually to churn**,
putting **₹10.08 Crore** in recurring revenue at risk.

This project builds a complete analytics solution that:
1. **Identifies** which customers will churn (XGBoost, AUC = 0.79)
2. **Quantifies** the revenue loss per customer (Customer Lifetime Value model)
3. **Recommends** a ₹50L retention budget allocation with projected **213% ROI**

---

## 📊 Key Business Numbers

| Metric | Value |
|---|---|
| Total Customers | 7,043 |
| Overall Churn Rate | 27.1% |
| Average Customer CLV | ₹61,013 |
| Total Revenue at Risk | ₹10.08 Crore |
| Retention Budget | ₹50 Lakhs |
| Customers Targeted | 1,404 |
| Revenue Protected | ₹1.57 Crore |
| **Net Retention ROI** | **213%** |

---

## 🗂️ Project Structure

```
telecom-churn-clv/
│
├── data/
│   ├── telco_churn.csv           ← Raw dataset (7,043 × 21)
│   └── telco_enriched.csv        ← Cleaned + engineered dataset
│
├── notebooks/
│   ├── 01_eda_cleaning.ipynb     ← Data cleaning + 6 EDA charts
│   ├── 02_clv_engineering.ipynb  ← CLV calculation + segmentation
│   ├── 03_model_shap.ipynb       ← XGBoost + SHAP + threshold tuning
│   └── 04_retention_budget.ipynb ← ROI calculator + recommendations
│
├── sql/
│   └── analytics_queries.sql     ← 5 business SQL queries
│
├── dashboard_data/               ← CSVs ready to connect to Power BI
│   ├── master_dashboard_table.csv
│   ├── predictions.csv
│   ├── q1_revenue_at_risk.csv
│   ├── q2_contract_tenure.csv
│   ├── q3_service_bundle.csv
│   ├── q4_retention_budget.csv
│   └── q5_payment_risk.csv
│
├── outputs/                      ← All chart images
│   ├── 01_churn_by_contract.png
│   ├── 02_churn_by_tenure.png
│   ├── 03_clv_segments.png
│   ├── 04_service_embedding.png
│   ├── 05_payment_churn.png
│   ├── 06_charges_dist.png
│   ├── 07_roc_confusion.png
│   ├── 08_shap_importance.png
│   ├── 09_decile_lift.png
│   ├── 10_retention_roi.png
│   └── 11_clv_distribution.png
│
├── memo/
│   └── CMO_Retention_Memo.md     ← Executive business recommendation
│
└── README.md
```

---

## ⚙️ Technologies Used

| Tool | Purpose |
|---|---|
| **Python** | EDA, feature engineering, CLV modeling |
| **pandas / numpy** | Data manipulation |
| **XGBoost** | Churn prediction model |
| **SHAP** | Model explainability |
| **scikit-learn** | Model evaluation, train/test split |
| **matplotlib / seaborn** | Visualisations |
| **SQL (PostgreSQL)** | Business analytics queries |
| **Power BI** | Interactive dashboard (5 pages) |
| **Excel** | Retention budget calculator |

---

## 🔍 Layer 1 — Data Cleaning & EDA

### Data Quality Issue Found
`TotalCharges` stored as string with 11 blank values (new customers, tenure=0).
```python
df['TotalCharges'] = pd.to_numeric(df['TotalCharges'], errors='coerce')
df['TotalCharges'].fillna(0, inplace=True)
```

### Key EDA Findings

| Finding | Insight |
|---|---|
| Month-to-Month churn = **37.7%** | 2.8× higher than annual contracts |
| Fiber Optic churn = **35%+** | Despite higher spend — quality issue signal |
| New customers (0–12m) churn = **47%** | Early tenure is highest risk window |
| Electronic check churn = **34%** | Highest-risk payment method |
| 8 services subscribed → **0% churn** | Bundle embedding is the best retention lever |

---

## ⚙️ Layer 2 — Feature Engineering + CLV

### New Features Created
```python
# Service embedding score
df['service_count'] = df[service_cols].apply(lambda x: (x=='Yes').sum(), axis=1)

# Spend intensity vs history
df['charge_ratio'] = df['MonthlyCharges'] / (df['TotalCharges'] + 1)

# Contract risk flags
df['is_month_to_month'] = (df['Contract']=='Month-to-month').astype(int)
df['no_tech_support']   = (df['TechSupport']=='No').astype(int)
df['elec_check']        = (df['PaymentMethod']=='Electronic check').astype(int)
```

### CLV Formula
```
CLV (₹) = Monthly Contribution / (Monthly Discount Rate + Monthly Churn Rate)

Where:
  Monthly Contribution = MonthlyCharges × 30% Gross Margin
  Monthly Discount Rate = 10% annual / 12
  Monthly Churn Rate = segment churn probability / 12
```

| CLV Segment | Avg CLV | Revenue at Risk |
|---|---|---|
| Low Value | ₹22,175 | ₹1.17 Cr |
| Medium Value | ₹46,385 | ₹3.07 Cr |
| High Value | ₹70,833 | ₹2.87 Cr |
| Premium | ₹1,04,682 | ₹2.98 Cr |

---

## 🤖 Layer 3 — Churn Prediction Model

### Model Comparison
| Model | AUC |
|---|---|
| Logistic Regression (baseline) | 0.80 |
| **XGBoost (final model)** | **0.79** |

### Optimal Threshold
Default threshold = 0.50 misses too many churners (expensive).
Optimised threshold = **0.54** maximises F1 score = **0.585**

### SHAP — Top Churn Drivers (Business Language)

| Rank | Driver | Interpretation |
|---|---|---|
| 1 | Month-to-Month Contract | Single biggest predictor. No long-term commitment = easy to leave |
| 2 | Customer Tenure | Longer tenure = lower churn. First 12 months are critical |
| 3 | Monthly Charges | Higher bills increase churn risk — price sensitivity signal |
| 4 | Electronic Check Payment | Manual payment = lower engagement with the brand |
| 5 | No Tech Support | Customers without support feel undervalued |

---

## 🗄️ Layer 4 — SQL Analytics (5 Business Queries)

See `sql/analytics_queries.sql` for full PostgreSQL code.

| Query | Business Question |
|---|---|
| Q1 | Revenue at Risk by CLV Segment |
| Q2 | Churn Rate by Contract × Tenure Band |
| Q3 | Service Bundle Embedding Effect (RANK) |
| Q4 | Retention Budget Optimiser (CTE) |
| Q5 | Payment Method Risk Profile (Window Function) |

---

## 📊 Layer 5 — Power BI Dashboard (5 Pages)

| Page | Title | Key Visual |
|---|---|---|
| 1 | Executive Overview | KPI cards, churn donut, monthly trend |
| 2 | Customer Segmentation | CLV scatter, segment matrix heatmap |
| 3 | Churn Drivers | SHAP bar, payment risk, service count line |
| 4 | Retention ROI Calculator | Slicer-driven ROI card (DAX) |
| 5 | Strategic Recommendations | 3-action retention playbook |

---

## 💡 The 3-Action Retention Playbook

### Action 1 — Contract Upgrade Campaign
- **Target:** 2,100+ Month-to-Month customers, tenure 6–18 months
- **Offer:** 1 free month if they switch to Annual contract
- **Expected impact:** Reduce segment churn from 37.7% → ~22%

### Action 2 — TechSupport Bundle for Fiber Customers
- **Target:** Fiber Optic customers without TechSupport
- **Offer:** Free TechSupport for 3 months
- **Expected impact:** Reduce Fiber churn from 35% → ~24%

### Action 3 — Early Tenure Loyalty Programme
- **Target:** All new customers in months 1–6
- **Offer:** Proactive outreach + loyalty points after 90 days
- **Expected impact:** Reduce 0–12m churn from 47% → ~32%

---

## ✅ Resume Bullet Points

```
• Predicted customer churn on 7,043 telecom subscribers using XGBoost (AUC 0.79);
  applied SHAP explainability to identify top 5 drivers in business language

• Computed Customer Lifetime Value (CLV) per segment; identified ₹10.08 Cr
  annual revenue at risk from high-probability churners

• Built a Retention ROI Calculator showing 213% ROI on a ₹50L targeted
  3-month discount campaign protecting ₹1.57 Cr in recurring revenue

• Delivered 5-page Power BI dashboard + CMO executive memo with 3 data-backed
  retention actions; reduced projected churn by 8–15 percentage points per segment
```

---

## 🎯 ATS Keywords

`Customer Churn Prediction` · `XGBoost` · `SHAP Explainability` · `Customer Lifetime Value (CLV)`
`Revenue at Risk` · `Retention Analytics` · `Feature Engineering` · `SQL Window Functions`
`Power BI DAX` · `Customer Segmentation` · `ROI Analysis` · `Cohort Analysis`
`Predictive Modeling` · `Class Imbalance` · `Business Recommendations`

---

*Built by Pankaj | BCA Graduate, Bengaluru City University | GitHub: pankajkumar-05*
