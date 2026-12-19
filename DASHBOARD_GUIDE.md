# Dashboard Guide (Power BI / Tableau)

Data source: `data/clean_retail.csv` + `data/rfm_segments.csv`
Relationship: `CustomerID` (one customer -> many transactions)

## Page 1 - Sales Overview
- KPI cards: Total Revenue, Orders, Customers, Avg Order Value
- Line chart: Revenue by Month
- Bar chart: Top 10 Products
- Map / bar: Revenue by Country
- Slicers: Month, Country

## Page 2 - Customer Segments
- Donut: Customers by Segment
- Bar: Revenue % by Segment
- Table: Top 20 customers (CustomerID, Segment, Monetary)
- Slicer: Segment

## Power BI DAX measures
Total Revenue = SUM(clean_retail[Revenue])
Orders = DISTINCTCOUNT(clean_retail[InvoiceNo])
Customers = DISTINCTCOUNT(clean_retail[CustomerID])
AOV = DIVIDE([Total Revenue], [Orders])

## Design rules
- Max 5-6 visuals per page
- One colour palette, clear titles that state the insight
  (e.g. "Champions = 12% of customers, 48% of revenue")
- Save screenshots in this folder for the README
