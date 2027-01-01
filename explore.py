import pandas as pd

df = pd.read_csv("fraudTrain.csv")

print(df.shape)
print(df.head())
print(df.dtypes)
print(df.isna().sum())
print(df["is_fraud"].value_counts())