##### \# Fraud Control Tower

##### 

End-to-end fraud detection pipeline and review dashboard built to prioritize high-risk transactions for manual investigation.

##### 

##### \## Overview

##### 

When fraud teams have limited bandwidth, reviewing every flagged alert is unrealistic. This project builds a reproducible ETL pipeline, star-schema data warehouse, and Power BI reporting layer to isolate high-value fraud early without overwhelming reviewers.

##### 

##### \## Validation Results (Unseen 2020 Data)

##### 

Detection thresholds were tuned on 2019 transactions and evaluated unchanged on 2020 holdout data to prevent leakage and overfitting.

##### 

A single baseline rule—\*\*transactions exceeding $500 occurring between 22:00 and 04:00\*\*—yielded the following out-of-sample performance:

##### 

| Metric | Value | Notes |

|---|---|---|

| Review Volume | 1,699 / 371,825 (0.46%) | Minimal queue burden for manual analysts |

| Precision | 55% | Over half of flagged alerts are confirmed fraud |

| Recall | 41% | Share of total fraudulent transactions caught |

| Value Captured | 69% ($845,365 / $1,220,266) | Majority of financial exposure intercepted |

##### 

##### \## Dashboards

##### 

##### \*\*Executive Overview\*\*  

!\[Overview](overview.png)

##### 

##### \*\*Analyst Review Queue\*\*  

!\[Review Queue](review\_queue.png)

##### 

##### \## Architecture

##### 

##### ```

Raw CSV -> Python (Batch Ingestion) -> SQL Server (raw -> staging -> warehouse) -> Power BI

##### ```

##### 

1\. \*\*Ingestion (`raw`):\*\* Python loads 1,296,675 transaction records in batches into SQL Server.

2\. \*\*Transformation (`staging`):\*\* SQL enforces data types and masks card numbers via hashing, retaining only the last four digits for downstream reference.

3\. \*\*Data Modeling (`warehouse`):\*\* Structured into a star schema consisting of one fact table and three dimension tables (`dim\_customer`, `dim\_merchant`, `dim\_date`).

4\. \*\*Rule Evaluation:\*\* Baseline fraud rule calibrated on 2019 data and validated unchanged against 2020 data.

5\. \*\*Reporting:\*\* Power BI consumes the warehouse layer directly, surfacing high-level KPIs and a prioritized review queue.

##### 

##### \## Data Integrity Checks

##### 

\- Confirmed exact row parity of \*\*1,296,675 records\*\* across `raw` and `staging`.

\- Verified uniqueness of all transaction IDs (zero duplicates).

\- Isolated \*\*7,506 confirmed fraud cases\*\* (0.58% base rate).

\- Reconciled warehouse row counts and aggregate transaction amounts against `staging`.

##### 

##### \## Data Source

##### 

\[Credit Card Transactions Fraud Detection](https://www.kaggle.com/datasets/kartik2112/fraud-detection) (`fraudTrain.csv`) via Kaggle. \*Note: This dataset is simulated and does not contain real customer transactions.\*

##### 

##### \## Known Limitations \& Roadmap

##### 

\- \*\*Simulated data:\*\* Precision, recall, and behavioral patterns may not generalize directly to production banking traffic.

\- \*\*Orchestration:\*\* Ingestion is currently executed manually; scheduled runs and incremental loads are not yet implemented.

\- \*\*Detection coverage:\*\* The single baseline rule misses \~59% of fraud volume. Planned additions include velocity checks (rapid repeat transactions) and card-level spend anomaly rules.

\- \*\*PII protection:\*\* The `raw` layer retains full simulated card numbers. Production deployment would require encryption at rest, role-based access controls, or upstream tokenization prior to ingestion.

