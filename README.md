# Global Sports Footwear Sales Analysis (2018–2026)

**Course Project — Probability & Statistics**

---

## Research Question

> *Which factors — among product price, discount percentage, units sold, customer income level, and sales channel — have the greatest effect on revenue per order in the global sports footwear market between 2018 and 2026?*

---

## Project Overview

This project analyzes a dataset of 30,000 sports footwear orders from 2018 to 2026, covering 6 major brands (Nike, Adidas, Puma, Reebok, ASICS, New Balance) across 6 countries (USA, UK, Germany, India, Pakistan, UAE).

The goal is to identify the main drivers of revenue using descriptive statistics, group comparisons, ANOVA, and linear regression.

---

## Dataset

**File:** `global_sports_footwear_sales_2018_2026 (1).csv`

**Rows:** 30,000 orders  
**Columns:** 18 variables

| Variable | Description |
|---|---|
| `order_date` | Date of the order |
| `brand` | Footwear brand (Nike, Adidas, Puma, Reebok, ASICS, New Balance) |
| `category` | Product category (Running, Basketball, Gym, Lifestyle, Training) |
| `gender` | Customer gender (Men, Women, Unisex) |
| `country` | Country of sale |
| `sales_channel` | Online or Retail Store |
| `base_price_usd` | Original price before discount |
| `discount_percent` | Discount applied (0%, 5%, 10%, 15%, 20%, 30%) |
| `final_price_usd` | Price after discount |
| `units_sold` | Number of units per order |
| `revenue_usd` | Total revenue generated |
| `customer_income_level` | High, Medium, or Low |
| `customer_rating` | Rating given by the customer (3.0–5.0) |

---

## Analysis Steps

### Step 1 — Load Packages
Loads `tidyverse`, `ggplot2`, `dplyr`, `scales`, and `broom`.

### Step 2 — Load and Understand the Data
Explores the dataset structure, checks for missing values, and summarizes key numeric variables.

### Step 3 — Prepare the Data
- Extracts `year` from `order_date`
- Creates `price_category` (Budget / Mid-range / Premium) from `base_price_usd`
- Checks for outliers in `revenue_usd`

### Step 4 — Descriptive Analysis
Visualizes key variables through histograms, bar charts, and line charts including:
- Distribution of revenue per order
- Distribution of discount levels
- Orders and revenue trends over time (2018–2026)
- Online vs Retail Store orders over time
- Income level vs price category purchased

### Step 5 — Group Comparison
Compares revenue between Online and Retail Store customers using a boxplot and Welch t-test.

### Step 6 — ANOVA
Compares revenue across all 6 brands using a one-way ANOVA and Tukey post-hoc test.

### Step 7 — Linear Regression
Models revenue as a function of price, discount, units sold, customer rating, sales channel, income level, and country. Interprets coefficients and model fit (R-squared).

---

## Key Findings

- **Price and units sold** are the only statistically significant drivers of revenue (R² = 0.93)
- Every $1 increase in price adds **$2.50** in revenue
- Every additional unit sold adds **$121** in revenue
- **Sales channel, brand, country, income level, and discounts** have no significant effect on revenue
- Revenue has remained **stable year over year** with no clear growth trend

---

## How to Run

1. Clone or download this repository
2. Open `footwear_analysis_final.R` in RStudio
3. Make sure the CSV file is in the same folder
4. Install required packages if needed:
```r
install.packages(c("tidyverse", "ggplot2", "dplyr", "scales", "broom"))
```
5. Run the script from top to bottom

> **Note:** The script uses `file.choose()` to load the CSV — a file picker window will open automatically. Simply navigate to the CSV and select it.

---

## Authors

| Name | 
|---|
| Nicolas Gonzalez |
| Kirsten Werner |
| Lou Guyot |
| Theo Coronges |
| Anita Zawadi |
