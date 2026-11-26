
import duckdb
import pandas as pd
import pickle
from pathlib import Path


# Project paths
PROJECT_DIR = Path(__file__).resolve().parent.parent
DB_PATH = PROJECT_DIR / "database" / "saas_dbt.duckdb"
MODEL_PATH = PROJECT_DIR / "subscription_model.pkl"


def predict_subscriptions():

    # Connect to DuckDB
    con = duckdb.connect(str(DB_PATH))

    try:
        # Read ML dataset
        df = con.execute("""
            SELECT *
            FROM ml_subscription_dataset
        """).df()

        # Preserve user IDs
        user_ids = df["user_id"].copy()

        # Prepare prediction features
        X_new = df.drop(
            columns=["user_id", "target_subscribed"]
        ).copy()

        # Load trained model
        with open(MODEL_PATH, "rb") as f:
            model = pickle.load(f)

        # Generate predictions
        predictions = model.predict(X_new)
        probabilities = model.predict_proba(X_new)[:, 1]

        # Create prediction results
        prediction_df = pd.DataFrame({
            "user_id": user_ids,
            "predicted_subscription": predictions,
            "subscription_probability": probabilities
        })

        # Save predictions to DuckDB
        con.register("prediction_df", prediction_df)

        con.execute("""
            CREATE OR REPLACE TABLE subscription_predictions AS
            SELECT *
            FROM prediction_df
        """)

        con.unregister("prediction_df")

        print(f"Predictions generated for {len(prediction_df)} users.")
        print("Prediction distribution:")
        print(prediction_df["predicted_subscription"].value_counts())
        print("Predictions saved to DuckDB.")

    finally:
        con.close()


if __name__ == "__main__":
    predict_subscriptions()
