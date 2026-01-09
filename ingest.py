import os
import pandas as pd

def ingest(batches, file):
    df_list = []

    for batch in batches:
        df = pd.read_csv(data_path+"/"+batch+"/"+file)
        df["ingestion_date"] = batch
        df_list.append(df)

    return pd.concat(df_list)

data_path = "./data"
out_path = "./ingested"

batches = sorted(os.listdir(data_path))

df_all_batch_metadata = ingest(batches, "batch_metadata.csv")
df_all_customer_orders = ingest(batches, "customer_orders.csv")
df_all_formulation_components = ingest(batches, "formulation_components.csv")
df_all_panel_ratings = ingest(batches, "panel_ratings.csv")
df_all_raw_material_prices = ingest(batches, "raw_material_prices.csv")

df_all_batch_metadata.to_csv(out_path+"/batch_metadata.csv", encoding='utf-8', index=False, header=True)
df_all_customer_orders.to_csv(out_path+"/customer_orders.csv", encoding='utf-8', index=False, header=True)
df_all_formulation_components.to_csv(out_path+"/formulation_components.csv", encoding='utf-8', index=False, header=True)
df_all_panel_ratings.to_csv(out_path+"/panel_ratings.csv", encoding='utf-8', index=False, header=True)
df_all_raw_material_prices.to_csv(out_path+"/raw_material_prices.csv", encoding='utf-8', index=False, header=True)