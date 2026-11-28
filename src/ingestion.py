import os
from sqlalchemy import create_engine, text
import pandas as pd
from dotenv import load_dotenv

load_dotenv()

def load_data():
    engine = create_engine(os.environ["DATABASE_URL"])
    
    df = pd.read_csv("data/raw/customer_churn.csv")
    df.columns = [c.strip().lower() for c in df.columns]
    df.columns = [c.strip().lower().replace(" ", "_") for c in df.columns]
    
    if "rownumber" in df.columns:
        df = df.drop(columns=["rownumber"])
        
    df = df.drop_duplicates(subset=["customerid"])
    
    df.to_sql("customers", engine, if_exists="replace", index=False)
    
    with engine.connect() as conn:
        count = conn.execute(text("SELECT COUNT(*) FROM customers;")).scalar()
        print(f"Success: Loaded {count} unique customer records into 'customers'.")

if __name__ == "__main__":
    load_data()