# Customer Segmentation & Sales Analysis

## Business Problem
An online retailer wants to know which customers generate the most revenue and
which are at risk of leaving, so marketing can run targeted campaigns.

## Key Findings  (fill after running - put numbers here!)
- Top 20% of customers generate 50% of revenue
- Champions are 20.3% of customers but 35.9% of revenue
- 22% customers are "At Risk" (no purchase in 90+ days)
- Revenue peaks in November

## Recommendations
1. Loyalty programme for Champions
2. Win-back discount for At Risk customers
3. Second-purchase offer for New customers

## Project Structure
```
generate_sample_data.py   -> creates sample data (skip if using Kaggle CSV)
data/                     -> raw + cleaned data
notebooks/01_cleaning_eda.ipynb
notebooks/02_rfm_segmentation.ipynb
sql/queries.sql
dashboard/                -> Power BI / Tableau + screenshots
```

## How to Run
1. `pip install -r requirements.txt`
2. Put the Kaggle "Online Retail" CSV in `data/online_retail.csv`
   (or run `python generate_sample_data.py` for sample data)
3. Run notebook 01, then 02
4. Load `data/clean_retail.csv` into PostgreSQL and run `sql/queries.sql`
5. Build the dashboard using `dashboard/DASHBOARD_GUIDE.md`
6. Note: This repo uses synthetic sample data (generate_sample_data.py).
7. The code also works with the real UCI Online Retail dataset from Kaggle.

## Tools
Python (pandas, scikit-learn), SQL (PostgreSQL), Power BI / Tableau
