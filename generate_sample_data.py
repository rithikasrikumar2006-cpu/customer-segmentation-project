"""
Creates data/online_retail.csv with the SAME columns as the UCI Online Retail dataset.
Use this to start immediately. Later, replace the file with the real Kaggle CSV
(the notebooks work with both).
Run:  python generate_sample_data.py
"""
import numpy as np
import pandas as pd

rng = np.random.default_rng(42)

products = pd.DataFrame({
    "StockCode": [f"P{1000+i}" for i in range(60)],
    "Description": [f"PRODUCT {i+1}" for i in range(60)],
    "UnitPrice": np.round(rng.uniform(0.5, 25, 60), 2),
})
countries = ["United Kingdom"] * 14 + ["Germany", "France", "EIRE", "Spain", "Netherlands", "Australia"]

# customer "personalities" -> gives realistic RFM spread
n_cust = 1200
cust_ids = np.arange(12000, 12000 + n_cust)
cust_country = rng.choice(countries, n_cust)
activity = rng.choice([0.4, 1, 2.5, 6], n_cust, p=[0.35, 0.35, 0.2, 0.1])   # orders / year
churn_day = rng.integers(60, 400, n_cust)                                      # some stop buying early

start = pd.Timestamp("2010-12-01")
rows, inv = [], 500000
for cid, ctry, act, cd in zip(cust_ids, cust_country, activity, churn_day):
    first = rng.integers(0, 330)
    last = 373 if rng.random() > 0.35 else min(373, first + cd)
    n_orders = max(1, int(rng.poisson(act * (last - first) / 365 + 0.5)))
    for _ in range(n_orders):
        day = rng.integers(first, max(first + 1, last))
        # seasonality: more orders Sep-Nov
        d = start + pd.Timedelta(days=int(day), hours=int(rng.integers(8, 18)), minutes=int(rng.integers(0, 60)))
        inv += 1
        for _ in range(rng.integers(1, 9)):
            p = products.iloc[rng.integers(0, len(products))]
            rows.append([str(inv), p.StockCode, p.Description, int(rng.integers(1, 13)), d, p.UnitPrice, cid, ctry])

df = pd.DataFrame(rows, columns=["InvoiceNo","StockCode","Description","Quantity","InvoiceDate","UnitPrice","CustomerID","Country"])

# dirty data on purpose (so cleaning step is meaningful)
ret = df.sample(frac=0.02, random_state=1).copy()
ret["InvoiceNo"] = "C" + ret["InvoiceNo"]; ret["Quantity"] = -ret["Quantity"]
guest = df.sample(frac=0.12, random_state=2).copy()
guest["InvoiceNo"] = guest["InvoiceNo"].astype(int) + 900000
guest["InvoiceNo"] = guest["InvoiceNo"].astype(str); guest["CustomerID"] = np.nan
dups = df.sample(frac=0.01, random_state=3)
bad = df.sample(20, random_state=4).copy(); bad["UnitPrice"] = 0
df = pd.concat([df, ret, guest, dups, bad]).sample(frac=1, random_state=5).sort_values("InvoiceDate")
df.to_csv("data/online_retail.csv", index=False, encoding="ISO-8859-1")
print("Saved data/online_retail.csv ->", df.shape)
