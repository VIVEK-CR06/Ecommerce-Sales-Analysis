\# 🛒 E-Commerce Sales \& Returns Analysis



An end-to-end Data Analytics project using \*\*MySQL, Microsoft Excel, and Power BI\*\* to analyze e-commerce sales performance, product trends, customer purchasing behaviour, payment transactions, and product returns.



\## 📌 Project Overview



This project analyzes three years of synthetic e-commerce transactional data, covering January 2023 to December 2025.



The objective is to transform raw data into meaningful business insights through database development, data cleaning, data profiling, data validation, SQL business analysis, Excel reporting, and interactive Power BI dashboards.



\*\*Project Domain:\*\* E-Commerce

\*\*Dataset Period:\*\* January 2023 – December 2025

\*\*Total Records:\*\* 472,035



\## 🎯 Business Objectives



\- Analyze overall sales and order performance.

\- Identify top-performing and low-performing products.

\- Understand customer purchasing behaviour and segmentation.

\- Evaluate payment success and failure rates.

\- Analyze refund trends and reasons.

\- Identify business insights to support data-driven decisions.



\## 🛠️ Tools \& Technologies



| Tool | Purpose |

|---|---|

| MySQL | Database creation, data cleaning, profiling, validation, and business analysis |

| Microsoft Excel | Data analysis, formulas, PivotTables, and dashboard creation |

| Power BI | Data modeling, DAX calculations, time intelligence, and interactive dashboards |



\## 📂 Dataset Overview



The project uses the Ecommerce Sales \& Returns Dataset v1.0.1, containing six relational tables.



| Table | Description | Records |

|---|---|---:|

| Customers | Customer information | 20,000 |

| Products | Product details | 1,200 |

| Orders | Order transactions | 100,000 |

| Order Items | Individual products within orders | 237,537 |

| Payments | Payment attempts and statuses | 105,388 |

| Refunds | Refund transactions and reasons | 7,910 |

| \*\*Total\*\* | | \*\*472,035\*\* |



\*\*Dataset characteristics:\*\*

\- Coverage: 2023–2025

\- Currency: USD

\- Source type: Synthetic educational data

\- No real customer or personal information



The original dataset documentation and data dictionary are available in the `DATA SET` folder.



\*\*Dataset attribution:\*\* Analytics Engineering, \*Ecommerce Sales \& Returns Dataset v1.0.1\*.

Dataset license: Creative Commons Attribution 4.0 International (CC BY 4.0).



\## 🔍 Project Workflow



\### 1. MySQL – Data Preparation \& Business Analysis



Used MySQL to develop the relational database and perform data preparation and analysis.



\*\*Database and Table Creation\*\*

\- Created the project database and six relational tables.

\- Defined primary keys and foreign key relationships.

\- Established the relational database structure.



\*\*Data Cleaning\*\*

\- Checked and handled data quality issues.

\- Standardized data for analysis.



\*\*Data Profiling\*\*

\- Examined record counts, data types, NULL values, duplicates, and inconsistencies.



\*\*Data Validation\*\*

\- Verified data consistency and relationships.

\- Performed validation checks on important metrics.



\*\*Business Analysis\*\*

\- Completed 20 business analysis questions.

\- Used SQL joins, subqueries, CTEs, aggregate functions, CASE statements, window functions, and date functions.



\### 2. Microsoft Excel – Data Analysis \& Dashboard



Developed an Excel dashboard supported by separate analytical worksheets.



Key areas:

\- Sales Analysis

\- Product Analysis

\- Customer Analysis

\- Payment \& Refund Analysis

\- Monthly Sales Analysis



Used Excel formulas, PivotTables, and visualizations to summarize business performance.



\### 3. Power BI – Interactive Dashboard



Developed a four-page interactive report using Power BI, a relational data model, and DAX measures.



\*\*Page 1 – Sales Overview\*\*

\- Total sales, orders, average order value, customers, and refunds.

\- Monthly sales trends.

\- Sales by product category and channel.

\- Annual sales performance.



\*\*Page 2 – Product Analysis\*\*

\- Top 10 and Bottom 10 products.

\- Product category sales comparison.

\- Product performance details.

\- Product category and product name filters.



\*\*Page 3 – Customer Analysis\*\*

\- Customer segmentation.

\- Top 10 customers by sales.

\- Customer purchase frequency.

\- Customer performance details.

\- Customer segment and customer ID filters.



\*\*Page 4 – Payments \& Returns\*\*

\- Payment attempts and success rate.

\- Payment method analysis.

\- Refund reason analysis.

\- Refund amount by reason.

\- Payment method and refund reason filters.



\## 📊 Power BI Dashboard Preview



\### 1. Sales Overview



!\[Sales Overview](POWER%20BI/Screenshots/Screenshot%202026-12-15%20160026.png)



\### 2. Product Analysis



!\[Product Analysis](POWER%20BI/Screenshots/Screenshot%202026-12-15%20160057.png)



\### 3. Customer Analysis



!\[Customer Analysis](POWER%20BI/Screenshots/Screenshot%202026-12-15%20160125.png)



\### 4. Payments \& Returns



!\[Payments and Returns](POWER%20BI/Screenshots/Screenshot%202026-12-15%20160152.png)



\## 📈 Key Business Findings



| Business Metric | Result |

|---|---:|

| Completed Sales (Subtotal) | $54.03 Million |

| Completed Orders | 89,114 |

| Average Order Value | $606.34 |

| Customers with Completed Orders | 19,766 |

| Total Refund Amount | $3.39 Million |

| Total Refund Transactions | 7,910 |

| Payment Success Rate | 92.06% |

| Repeat Customer Rate | 94.44% |



\### Additional Insights



\- Apparel recorded the highest completed item sales among product categories.

\- Organic was the highest-revenue acquisition channel based on completed order totals.

\- Repeat customers accounted for 94.44% of customers with completed orders.

\- Damaged products were the most frequent refund reason.

\- Customer returns accounted for the highest refund amount among refund reasons.

\- Completed sales showed modest year-over-year growth from 2023 to 2025.



\## 📁 Repository Structure



```text

Ecommerce-Sales-Analysis/

│

├── DATA SET/

│   ├── customers.csv

│   ├── products.csv

│   ├── orders.csv

│   ├── order\\\\\\\_items.csv

│   ├── payments.csv

│   ├── refunds.csv

│   ├── DATA\\\\\\\_DICTIONARY.md

│   ├── LICENSE.txt

│   └── README.md

│

├── SQL/

│   └── QUERIES/

│       ├── database\\\\\\\_and\\\\\\\_table\\\\\\\_creation.sql

│       ├── data\\\\\\\_cleaning.sql

│       ├── data\\\\\\\_profiling.sql

│       ├── data\\\\\\\_validation.sql

│       └── business\\\\\\\_analysis.sql

│

├── EXCEL/

│   ├── Ecommerce\\\\\\\_sales\\\\\\\_analysis.xlsx

│   ├── acquisition\\\\\\\_channel\\\\\\\_analysis.csv

│   ├── completed\\\\\\\_orders\\\\\\\_1.csv

│   ├── completed\\\\\\\_orders\\\\\\\_2.csv

│   ├── customer\\\\\\\_analysis.csv

│   ├── product\\\\\\\_analysis.csv

│   └── Other analysis CSV files

│

├── POWER BI/

│   ├── Ecommerce\\\\\\\_Sales\\\\\\\_Analysis.pbix

│   └── Screenshots/

│       ├── Executive Overview.png

│       ├── Product Analysis.png

│       ├── Customer Analysis.png

│       └── Payments \\\& Refunds Analysis.png

│

└── README.md

```



\## 💡 Skills Demonstrated



\- SQL and Relational Database Management

\- Data Cleaning and Data Validation

\- Data Profiling and Exploratory Data Analysis

\- Microsoft Excel and PivotTables

\- Power BI Dashboard Development

\- DAX and Time Intelligence

\- Data Modeling

\- Business Intelligence

\- Data Visualization

\- Analytical Problem Solving



\## 🏁 Conclusion



This project provided hands-on experience in the complete data analytics lifecycle, from database creation and data preparation to SQL-based business analysis, Excel reporting, and interactive Power BI dashboard development.



It demonstrates how raw transactional data can be transformed into meaningful insights to understand business performance and support informed decision-making.



\---



\*\*Thank you for exploring this project!\*\*

