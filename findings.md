# E-Commerce Funnel & Revenue Analytics (Google BigQuery + Power BI)

An end-to-end e-commerce conversion funnel and revenue analytics project connecting **Google BigQuery** to **Power BI**. This project analyzes **9,381 user events** across **5,000 unique visitors** and **826 completed purchases** ($87,975.11 total revenue), diagnosing where customers drop off, comparing channel efficiency versus volume, and translating metrics into prioritized recommendations for Sales and Marketing.

---

## Executive KPI Summary

| Metric | Value | Note |
| :--- | ---: | :--- |
| **Total Unique Visitors (`page_view`)** | 5,000 | Top-of-funnel baseline |
| **Add to Cart (`add_to_cart`)** | 1,553 | 31.06% of visitors |
| **Checkout Start (`checkout_start`)** | 1,103 | 71.02% of cart users |
| **Payment Info (`payment_info`)** | 899 | 81.50% of checkouts |
| **Completed Orders (`purchase`)** | 826 | 91.88% of payment info |
| **Overall Conversion Rate** | **16.52%** | 826 / 5,000 visitors |
| **Total Revenue** | **$87,975.11** | Displayed as `87.98K` on dashboard |
| **Average Order Value (AOV)** | **$106.51** | Revenue per order |
| **Avg. View → Cart Time** | **11.16 min** | Converters only (826 users) |
| **Avg. Cart → Purchase Time** | **13.47 min** | Converters only (826 users) |
| **Avg. Total Journey Time** | **24.63 min** | Converters only (826 users) |

---

## Channel Performance Breakdown

| Traffic Source | Views | Cart Adds | Orders | Revenue | View → Cart % | Cart → Purchase % | Overall Conv. % |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **Organic** | 2,038 | 669 | 343 | $37,279.98 | 32.83% | 51.27% | 16.83% |
| **Paid Ads** | 968 | 358 | 204 | $21,487.54 | 36.98% | 56.98% | 21.07% |
| **Email** | 522 | 326 | 177 | $17,876.75 | 62.45% | 54.29% | 33.91% |
| **Social** | 1,472 | 200 | 102 | $11,330.84 | 13.59% | 51.00% | 6.93% |

---

## Key Analytical Findings

1. **The Biggest Active-Shopper Leak Is Cart-to-Checkout:** Out of 1,553 users who add an item to their cart, **450 users (28.98%)** drop off before starting checkout—making this the steepest friction point after initial product browsing. Once users enter payment info (899), **91.88%** complete the purchase (826).
2. **Pre-Cart Intent—Not Checkout—Drives Channel Disparity:** Once a user adds an item to their cart, purchase rates are remarkably consistent across every traffic source (**51.00% to 56.98%**). The massive gap in overall conversion between **Email (33.91%)** and **Social (6.93%)** happens almost entirely between `page_view` and `add_to_cart`.
3. **Volume vs. Efficiency Trade-Off:**
   * **Organic** is the primary revenue engine (**$37,279.98**, 42.4% of total revenue) driven by volume (2,038 views).
   * **Email** is the highest-efficiency channel (**33.91%** overall conversion, **62.45%** add-to-cart rate) but has the smallest audience (522 views).
   * **Social** attracts the second-highest traffic (1,472 views) yet produces the lowest revenue (**$11,330.84**) because only **13.59%** of visitors add to cart.
4. **Converter Journey Speed (~24.6 Minutes):** Buyers spend **11.16 minutes** evaluating products before adding to cart and **13.47 minutes** completing the purchase. This reflects *only* the 826 buyers and excludes the 4,174 non-converting visitors.

---

## Prioritized Recommendations

* **Scale Email Capture & Lifecycle Flows (High ROI):** Email converts at nearly **5×** the rate of Social and **2×** the rate of Organic. Expand list-growth incentives (on-site capture, post-view offers) and automated browse-abandonment sequences.
* **Audit Social Creative-to-Landing-Page Alignment (High Volume Lever):** Fix the 86.4% pre-cart drop-off on Social by matching ad messaging to landing pages, improving above-the-fold value propositions, and retargeting warm social visitors.
* **Reduce Cart-to-Checkout Friction (Immediate Revenue Recovery):** Recover a share of the 450 abandoned carts by surfacing shipping costs and return policies directly in the cart drawer, simplifying checkout steps, and deploying timely cart-abandonment reminders.
* **Optimize Organic Product Pages:** Since Organic already drives the largest revenue share, incremental lifts in product clarity, reviews, and trust signals will compound total revenue without increasing ad spend.

---

## Dashboard Overview

![E-Commerce Funnel & Revenue Performance Dashboard](ecommerce_performance.png)

The Power BI dashboard (`ecommerce_performance.pbix`) uses a dark-mode executive layout structured into:
* **Top Banner:** Project title and headline KPI strip (`9,381 Events | 5,000 Visitors | 826 Orders | $87.98K Revenue`).
* **Left & Center (2×2 Grid):**
  * *Channel Conversion Rates (%)* — clustered column comparison across channels.
  * *Customer Journey Funnel* — stage-by-stage progression from views to purchases.
  * *Total Purchases by Traffic Source* — ranked order volume bar chart.
  * *Traffic Volume vs. Conversion Rate* — combo chart contrasting reach against efficiency.
* **Right Column (7 KPI Cards):** Revenue, Orders, Conversion Rate, Avg. Order Value, and Time-to-Conversion breakdowns.

---

## Technical Review & Known Limitations

A critical review of the underlying BigQuery SQL and Power BI model identified the following methodological and engineering constraints to keep in mind:

* **Integer Division Truncation (SQL):** Original queries using `* 100 /` divide two `INT64` values in BigQuery, truncating decimals before `ROUND()` executes (e.g., Social's `6.93%` truncates to `6%`). For production queries, multiply by `100.0` and wrap with `SAFE_DIVIDE(..., ...)`.
* **Survivorship Bias in Time-to-Conversion:** Filtering `HAVING MIN(purchase_time) IS NOT NULL` measures only the 826 converters. Furthermore, using `MIN(event_date)` grouped by `user_id` assumes a single linear session per user; multi-session tracking requires a `session_id` key.
* **Power BI Formatting & Aggregation:**
  * The **Conversion Rate** card displays `0.17` (decimal ratio) rather than `16.5%`. Format as a percentage (`0.0%`).
  * Right-hand KPI cards and charts rely on pre-aggregated BigQuery summary tables (`Funel_by_source`, `funel_summ`, `Revenue_Funel`, `time_to_conversion`). Because averages and rates should not be summed across slices, adding future slicers (e.g., date or product) should use explicit DAX `DIVIDE()` / `AVERAGE()` measures rather than implicit `Sum of` aggregations.
* **Minor Schema Naming Hygiene:** Future iterations should standardize aliases (e.g., `avg_view_to_cart_minutes` instead of `chart`, `cart_to_purchase_conversion_rate` instead of `car`) and rename the BigQuery dataset/table to descriptive snake_case names.

---

## Repository Structure

```text
├── data/
│   └── user_events.csv            # Raw event dataset (9,381 rows, 5,000 users)
├── sql/
│   └── funnel_analysis.sql        # BigQuery SQL queries (CTE funnel, source, timing, revenue)
├── powerbi/
│   └── ecommerce_performance.pbix # Power BI dashboard file
├── docs/
│   └── findings_and_recommendations.md
├── ecommerce_performance.png      # Dashboard screenshot
└── README.md
```

---

## How to Reproduce

1. Load `user_events.csv` into Google BigQuery (standard SQL).
2. Run the CTE queries in `sql/funnel_analysis.sql` (using `SAFE_DIVIDE(numerator * 100.0, denominator)` for exact decimal precision).
3. Connect Power BI Desktop to the resulting BigQuery tables or views.
4. Apply percentage (`0.0%`) and currency (`$#,##0.00`) formatting to KPI cards and replace implicit `Sum` aggregations with explicit DAX measures if adding interactive slicers.