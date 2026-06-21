# SQL E-commerce Analysis

## Project Overview

This project presents an SQL analysis of an e-commerce dataset from Olist, a Brazilian online marketplace. The goal of the project was to explore sales performance, customer behavior, product categories, sellers, payment methods, delivery performance, and customer reviews using SQL Server.

The analysis was performed in SQL Server Management Studio using multiple SQL scripts focused on data checking, sales analysis, customer analysis, product and seller performance, delivery performance, and final business insights.

## Dataset

The dataset used in this project is the Brazilian E-Commerce Public Dataset by Olist, available on Kaggle:

https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains information about orders, customers, products, sellers, payments, reviews, and delivery dates.

## Tools Used

* SQL Server Management Studio
* SQL Server Express
* SQL
* CSV files
* GitHub

## Project Structure

```text
sql-ecommerce-analysis
│
├── sql
│   ├── 01_data_check.sql
│   ├── 02_sales_analysis.sql
│   ├── 03_customer_analysis.sql
│   ├── 04_product_seller_analysis.sql
│   ├── 05_delivery_review_analysis.sql
│   └── 06_final_insights.sql
│
├── results
│   ├── main_kpis.csv
│   ├── monthly_revenue.csv
│   ├── top_categories_by_revenue.csv
│   ├── top_customer_states.csv
│   ├── top_sellers_by_revenue.csv
│   ├── payment_type_performance.csv
│   ├── delivery_performance.csv
│   ├── review_score_by_delivery_status.csv
│   ├── avg_delivery_time_by_review_score.csv
│   └── customer_frequency_groups.csv
│
├── images
│   └── sql-results-preview.png
│
└── README.md
```

## SQL Analysis Files

### 01_data_check.sql

This file contains basic checks performed after importing the dataset into SQL Server. It includes table previews, row counts, duplicate checks, missing value checks, and data type conversion checks.

### 02_sales_analysis.sql

This file focuses on sales performance, including total revenue, monthly revenue, average order value, revenue by customer state, product category performance, sellers, and payment methods.

### 03_customer_analysis.sql

This file analyzes customer distribution, customer locations, revenue by customer state, top customers, and customer purchase frequency.

### 04_product_seller_analysis.sql

This file focuses on product categories, top products, seller performance, revenue by seller state, freight values, and product characteristics such as weight and dimensions.

### 05_delivery_review_analysis.sql

This file analyzes delivery performance and customer reviews. It includes delivery times, delayed orders, review score distribution, and the relationship between delivery delays and customer ratings.

### 06_final_insights.sql

This file summarizes the main business insights from the analysis and exports the most important results used in this project.

## Data Import Notes

During the import process, one of the CSV files was not imported correctly through the SSMS Import Wizard because SQL Server detected an incorrect data type for one of the columns. To solve this, I manually created the `reviews` table with appropriate text data types and imported the file using `BULK INSERT`.

I also cleaned and renamed imported tables and columns to make the database easier to analyze.

## Preview

![SQL Results Preview](images/sql-results-preview.png)

## Key Business Metrics

The final analysis showed the following main KPIs:

| Metric              |         Value |
| ------------------- | ------------: |
| Delivered orders    |        96,478 |
| Unique customers    |        93,358 |
| Total revenue       | 13,221,981.11 |
| Average order value |        137.04 |
| Number of sellers   |         2,970 |

## Key Insights

### Sales Performance

The dataset contains over 96,000 delivered orders and more than 93,000 unique customers. Total revenue from delivered orders reached approximately 13.22M, with an average order value of around 137.04.

Monthly revenue increased strongly during 2017 and remained high throughout 2018. The strongest months in the analyzed period were mainly in late 2017 and the first half of 2018.

### Product Categories

The highest revenue-generating product categories were:

| Product Category      | Total Revenue |
| --------------------- | ------------: |
| health_beauty         |  1,258,681.34 |
| watches_gifts         |  1,205,005.68 |
| bed_bath_table        |  1,036,988.68 |
| sports_leisure        |    988,048.97 |
| computers_accessories |    911,954.32 |

Health and beauty, watches and gifts, and bed and bath products were among the strongest categories by revenue.

### Customer Locations

The highest revenue came from the following customer states:

| State | Total Revenue |
| ----- | ------------: |
| SP    |  5,067,633.16 |
| RJ    |  1,759,651.13 |
| MG    |  1,552,481.83 |
| RS    |    728,897.47 |
| PR    |    666,063.51 |

São Paulo generated the highest revenue by a large margin, followed by Rio de Janeiro and Minas Gerais.

### Payment Methods

Credit card was the dominant payment method by total payment value, followed by boleto.

| Payment Type | Total Payment Value |
| ------------ | ------------------: |
| credit_card  |       12,542,084.19 |
| boleto       |        2,869,361.27 |
| voucher      |          379,436.87 |
| debit_card   |          217,989.79 |

### Delivery Performance and Reviews

Most delivered orders arrived on time.

| Delivery Status | Number of Orders |
| --------------- | ---------------: |
| On time         |           88,644 |
| Delayed         |            7,826 |

The analysis also showed a clear difference in customer review scores between on-time and delayed deliveries.

| Delivery Status | Average Review Score |
| --------------- | -------------------: |
| On time         |                 4.29 |
| Delayed         |                 2.57 |

Delayed deliveries were connected with much lower customer ratings. Orders with 1-star reviews had an average delivery time of 21 days, while orders with 5-star reviews had an average delivery time of 10 days.

### Customer Purchase Frequency

Most customers purchased only once.

| Customer Group     | Number of Customers |
| ------------------ | ------------------: |
| One-time customer  |              90,557 |
| Returning customer |               2,754 |
| Frequent customer  |                  47 |

This suggests that customer retention was limited and could be an important area for business improvement.

## Business Recommendations

Based on the analysis, the following recommendations can be made:

* Improve delivery performance, especially for orders at risk of delay, because delayed deliveries are connected with much lower review scores.
* Focus on high-performing categories such as health and beauty, watches and gifts, and bed and bath products.
* Pay special attention to São Paulo, Rio de Janeiro, and Minas Gerais, as these states generate the highest revenue.
* Investigate customer retention strategies, since most customers purchased only once.
* Monitor seller performance to identify top sellers and understand what drives their strong results.

## What I Learned

While working on this project, I practiced:

* importing CSV files into SQL Server,
* solving import problems and incorrect data type detection,
* using `BULK INSERT`,
* checking data quality,
* using joins across multiple tables,
* creating CTEs,
* aggregating data with `GROUP BY`,
* calculating KPIs,
* analyzing sales, customers, products, sellers, payments, deliveries, and reviews,
* exporting SQL results to CSV,
* preparing a SQL project for GitHub.

## Files Included

* SQL scripts with full analysis
* CSV files with exported final results
* Screenshot preview of SQL results
* README documentation
