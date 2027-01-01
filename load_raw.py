import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.types import NVARCHAR

engine = create_engine(
    "mssql+pyodbc://localhost/fraud_control_tower"
    "?driver=ODBC+Driver+18+for+SQL+Server"
    "&trusted_connection=yes&TrustServerCertificate=yes",
    fast_executemany=True
)

mode = "replace"
total = 0

for chunk in pd.read_csv("fraudTrain.csv", dtype=str, chunksize=10000):
    chunk.to_sql("transactions", engine, schema="raw",
                 if_exists=mode, index=False,
                 dtype={col: NVARCHAR(255) for col in chunk.columns})
    mode = "append"
    total += len(chunk)
    print(total, "rows loaded")