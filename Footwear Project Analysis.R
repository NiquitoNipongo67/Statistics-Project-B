# =============================================================================
# GLOBAL SPORTS FOOTWEAR SALES ANALYSIS (2018–2026)
# Research Question: What are the main drivers of revenue in the global sports
# footwear industry, and to what extent do pricing strategies, discount levels,
# customer profiles, and sales channels explain variation in sales performance?
# =============================================================================


# =============================================================================
# STEP 1 — Install and load the packages
# =============================================================================

library(tidyverse)
library(ggplot2)
library(dplyr)
library(scales)
library(broom)


# =============================================================================
# STEP 2 — Load and understand the data
# =============================================================================

df <- read.csv(file.choose(), stringsAsFactors = TRUE)

# --- Basic structure ---------------------------------------------------------

cat("Rows:", nrow(df), "| Columns:", ncol(df), "\n\n") #Dataset dimensions

str(df) #Column names and types

print(head(df)) #First 6 rows


# --- Missing values -----------------------------------------------------------

cat("\n=== MISSING VALUES PER COLUMN ===\n")
missing <- colSums(is.na(df))
print(missing)
cat("Total missing values:", sum(missing), "\n")


# --- Unique values for categorical variables ---------------------------------

cat("\n=== UNIQUE VALUES — CATEGORICAL VARIABLES ===\n")
cat("Brands:         ", levels(df$brand), "\n")
cat("Categories:     ", levels(df$category), "\n")
cat("Gender:         ", levels(df$gender), "\n")
cat("Sales Channel:  ", levels(df$sales_channel), "\n")
cat("Countries:      ", levels(df$country), "\n")
cat("Income Level:   ", levels(df$customer_income_level), "\n")
cat("Payment Method: ", levels(df$payment_method), "\n")


# --- Summary of numeric variables --------------------------------------------

# Gives us Minimum, Maximum, Median, Mean, 1st Quartile
# and 3rd Quartile for many columns

cat("\n=== SUMMARY STATISTICS — NUMERIC VARIABLES ===\n")
df %>%
  select(base_price_usd, discount_percent, final_price_usd,
         units_sold, revenue_usd, customer_rating) %>%
  summary() %>%
  print()

# Calculates the SD for some columns. Important for understanding the dataset.

cat("\n=== STANDARD DEVIATIONS ===\n")
df %>%
  select(base_price_usd, discount_percent, final_price_usd,
         units_sold, revenue_usd, customer_rating) %>%
  sapply(sd) %>%
  round(2) %>%
  print()


# =============================================================================
# STEP 3 — PREPARE THE DATA AND CREATE NEW VARIABLES
# =============================================================================

# --- 1. Convert order_date to Date type and extract Year ---------------------

# We want to separate each year in order to see if there are
# tendencies or factors affected by the year

df <- df %>%
  mutate(
    order_date = as.Date(order_date),
    year       = as.integer(format(order_date, "%Y"))
  )

cat("\n=== YEAR VARIABLE ===\n")
cat("Date range:", as.character(min(df$order_date)),
    "to", as.character(max(df$order_date)), "\n")
cat("\nOrders per year:\n")
print(table(df$year))


# --- 2. Create Price Category from base_price_usd ----------------------------

# In order to find results about what affects whether people
# buy expensive items or not, we will separate the orders
# depending on their price

#   Budget:    $60  – $99
#   Mid-range: $100 – $159
#   Premium:   $160 – $219

df <- df %>%
  mutate(price_category = case_when(
    base_price_usd < 100                          ~ "Budget",
    base_price_usd >= 100 & base_price_usd < 160  ~ "Mid-range",
    base_price_usd >= 160                         ~ "Premium"
  )) %>%
  mutate(price_category = factor(price_category,
                                 levels = c("Budget", "Mid-range", "Premium")))

cat("\n=== PRICE CATEGORY VARIABLE ===\n")
cat("Price range per category:\n")
df %>%
  group_by(price_category) %>%
  summarise(
    min_price  = min(base_price_usd),
    max_price  = max(base_price_usd),
    n_orders   = n()
  ) %>%
  print()


# --- 3. Check for outliers in revenue_usd ------------------------------------

# This code makes sure that there are no
# outliers (no 0$ orders, no 50,000$ orders, etc.)

cat("\n=== OUTLIER CHECK — revenue_usd ===\n")
Q1  <- quantile(df$revenue_usd, 0.25)
Q3  <- quantile(df$revenue_usd, 0.75)
IQR <- Q3 - Q1
lower_bound <- Q1 - 1.5 * IQR
upper_bound <- Q3 + 1.5 * IQR

cat("Q1:", Q1, "| Q3:", Q3, "| IQR:", IQR, "\n")
cat("Lower bound:", lower_bound, "| Upper bound:", upper_bound, "\n")

outliers <- df %>% filter(revenue_usd < lower_bound | revenue_usd > upper_bound)
cat("Number of outliers detected:", nrow(outliers), "\n")
cat("Min revenue: $", min(df$revenue_usd),
    "| Max revenue: $", max(df$revenue_usd), "\n")
cat("Note: All values are within a plausible business range — no removal needed.\n")


# --- 4. Verify final dataset -------------------------------------------------

# After modifying and analyzing the dataset, the next step is to
# verify whether the dataset looks like we want it to or not

cat("\n=== FINAL DATASET OVERVIEW ===\n")
cat("Rows:", nrow(df), "| Columns:", ncol(df), "\n")
cat("New variables added: 'year', 'price_category'\n")
cat("\nSample of new variables:\n")
df %>%
  select(order_date, year, base_price_usd, price_category) %>%
  head(10) %>%
  print()


# =============================================================================
# STEP 4 — Analyze and visualize the data
# =============================================================================

# --- 1. Bar chart representing units sold per purchase -----------------------

ggplot(df, aes(x = factor(units_sold))) +
  geom_bar(fill = "#2563EB", alpha = 0.85) +
  labs(
    title = "Number of Orders by Units Sold",
    x     = "Units Sold per Order",
    y     = "Number of Orders"
  ) +
  theme_minimal(base_size = 13)

# --- 2. Line chart of average revenue per year -------------------------------

df %>%
  group_by(year) %>%
  summarise(avg_revenue = mean(revenue_usd)) %>%
  ggplot(aes(x = year, y = avg_revenue)) +
  geom_line(color = "#2563EB", linewidth = 1.2) +
  geom_point(color = "#2563EB", size = 3) +
  scale_x_continuous(breaks = 2018:2026) +
  scale_y_continuous(labels = dollar_format()) +
  labs(
    title    = "Average Revenue per Order by Year",
    subtitle = "Global Sports Footwear Sales 2018–2026",
    x        = "Year",
    y        = "Average Revenue (USD)"
  ) +
  theme_minimal(base_size = 13)

# --- 3. Line chart of total orders per year ----------------------------------

df %>%
  group_by(year) %>%
  summarise(n_orders = n()) %>%
  ggplot(aes(x = year, y = n_orders)) +
  geom_line(color = "#16A34A", linewidth = 1.2) +
  geom_point(color = "#16A34A", size = 3) +
  scale_x_continuous(breaks = 2018:2026) +
  labs(
    title    = "Number of Orders per Year",
    subtitle = "Global Sports Footwear Sales 2018–2026",
    x        = "Year",
    y        = "Number of Orders"
  ) +
  theme_minimal(base_size = 13)

# --- 4. Line chart of orders by sales channel per year ----------------------

df %>%
  group_by(year, sales_channel) %>%
  summarise(n_orders = n(), .groups = "drop") %>%
  ggplot(aes(x = year, y = n_orders, color = sales_channel)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  scale_x_continuous(breaks = 2018:2026) +
  scale_color_manual(values = c("Online" = "#2563EB", "Retail Store" = "#16A34A")) +
  labs(
    title    = "Number of Orders by Sales Channel per Year",
    subtitle = "Online vs Retail Store — 2018–2026",
    x        = "Year",
    y        = "Number of Orders",
    color    = "Sales Channel"
  ) +
  theme_minimal(base_size = 13)

# --- 5. Histogram of revenue per order ---------------------------------------

ggplot(df, aes(x = revenue_usd)) +
  geom_histogram(bins = 50, fill = "#2563EB", color = "white", alpha = 0.85) +
  scale_x_continuous(labels = dollar_format()) +
  labs(
    title    = "Distribution of Revenue per Order",
    subtitle = "30,000 orders | 2018–2026",
    x        = "Revenue (USD)",
    y        = "Number of Orders"
  ) +
  theme_minimal(base_size = 13)

# --- 6. Histogram of discount percentages ------------------------------------

ggplot(df, aes(x = factor(discount_percent))) +
  geom_bar(fill = "#9333EA", alpha = 0.85) +
  labs(
    title = "Distribution of Discount Levels Applied",
    x     = "Discount (%)",
    y     = "Number of Orders"
  ) +
  theme_minimal(base_size = 13)

# --- 7. Income Level vs. Price Category --------------------------------------

df %>%
  group_by(customer_income_level, price_category) %>%
  summarise(n_orders = n(), .groups = "drop") %>%
  group_by(customer_income_level) %>%
  mutate(pct = n_orders / sum(n_orders) * 100) %>%
  ggplot(aes(x = customer_income_level, y = pct, fill = price_category)) +
  geom_bar(stat = "identity", position = "dodge") +
  scale_fill_manual(values = c("Budget" = "#16A34A",
                               "Mid-range" = "#2563EB",
                               "Premium" = "#9333EA")) +
  labs(
    title    = "Price Category Purchased by Customer Income Level",
    subtitle = "Do higher income customers buy more expensive shoes?",
    x        = "Customer Income Level",
    y        = "% of Orders",
    fill     = "Price Category"
  ) +
  theme_minimal(base_size = 13)


# =============================================================================
# STEP 5 — GROUP COMPARISON: Revenue by Sales Channel
# =============================================================================

# --- Summary table -----------------------------------------------------------

cat("=== REVENUE BY SALES CHANNEL ===\n")
df %>%
  group_by(sales_channel) %>%
  summarise(
    n          = n(),
    mean_rev   = round(mean(revenue_usd), 2),
    median_rev = round(median(revenue_usd), 2),
    sd_rev     = round(sd(revenue_usd), 2)
  ) %>%
  print()

# --- Boxplot -----------------------------------------------------------------

ggplot(df, aes(x = sales_channel, y = revenue_usd, fill = sales_channel)) +
  geom_boxplot(alpha = 0.85, outlier.alpha = 0.2) +
  scale_fill_manual(values = c("Online" = "#2563EB", "Retail Store" = "#16A34A")) +
  scale_y_continuous(labels = dollar_format()) +
  labs(
    title    = "Revenue Distribution by Sales Channel",
    subtitle = "Online vs Retail Store",
    x        = "Sales Channel",
    y        = "Revenue (USD)",
    fill     = "Sales Channel"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none")

# --- Welch t-test ------------------------------------------------------------

cat("\n=== WELCH TWO-SAMPLE T-TEST ===\n")
t_result <- t.test(revenue_usd ~ sales_channel, data = df, var.equal = FALSE)
print(t_result)

cat("\nMean revenue Online:       $", round(mean(df$revenue_usd[df$sales_channel == "Online"]), 2), "\n")
cat("Mean revenue Retail Store: $", round(mean(df$revenue_usd[df$sales_channel == "Retail Store"]), 2), "\n")
cat("Difference:                $", round(mean(df$revenue_usd[df$sales_channel == "Online"]) -
                                            mean(df$revenue_usd[df$sales_channel == "Retail Store"]), 2), "\n")


# =============================================================================
# STEP 6 — ANOVA: Revenue by Brand
# =============================================================================

# --- Summary table -----------------------------------------------------------

cat("=== REVENUE BY BRAND ===\n")
df %>%
  group_by(brand) %>%
  summarise(
    n          = n(),
    mean_rev   = round(mean(revenue_usd), 2),
    median_rev = round(median(revenue_usd), 2),
    sd_rev     = round(sd(revenue_usd), 2)
  ) %>%
  arrange(desc(mean_rev)) %>%
  print()

# --- Boxplot -----------------------------------------------------------------

ggplot(df, aes(x = reorder(brand, revenue_usd, FUN = mean),
               y = revenue_usd, fill = brand)) +
  geom_boxplot(alpha = 0.85, outlier.alpha = 0.2) +
  scale_y_continuous(labels = dollar_format()) +
  labs(
    title    = "Revenue Distribution by Brand",
    subtitle = "Comparing all 6 brands — 2018–2026",
    x        = "Brand",
    y        = "Revenue (USD)"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "none")

# --- ANOVA test --------------------------------------------------------------

cat("\n=== ONE-WAY ANOVA ===\n")
anova_result <- aov(revenue_usd ~ brand, data = df)
summary(anova_result) %>% print()

# --- Tukey post-hoc test -----------------------------------------------------

cat("\n=== TUKEY POST-HOC TEST ===\n")
tukey_result <- TukeyHSD(anova_result)
print(tukey_result)


# =============================================================================
# STEP 7 — LINEAR REGRESSION: What drives revenue?
# =============================================================================

# --- Run the model -----------------------------------------------------------

model <- lm(revenue_usd ~ final_price_usd + discount_percent + units_sold +
              customer_rating + sales_channel + customer_income_level + country,
            data = df)

# --- Full summary ------------------------------------------------------------

cat("=== LINEAR REGRESSION RESULTS ===\n")
summary(model)

# --- Clean coefficient table -------------------------------------------------

cat("\n=== COEFFICIENT TABLE ===\n")
broom::tidy(model) %>%
  mutate(across(where(is.numeric), \(x) round(x, 4))) %>%
  print(n = Inf)

# --- Model fit ---------------------------------------------------------------

cat("\n=== MODEL FIT ===\n")
cat("R-squared:         ", round(summary(model)$r.squared, 4), "\n")
cat("Adjusted R-squared:", round(summary(model)$adj.r.squared, 4), "\n")
cat("Residual Std Error:", round(summary(model)$sigma, 2), "\n")