
import duckdb
from pathlib import Path

# Project paths
PROJECT_DIR = Path(__file__).resolve().parent.parent
DATA_DIR = PROJECT_DIR / "data"
DB_PATH = PROJECT_DIR / "database" / "saas_dbt.duckdb"

# Tables to load
TABLES = ["users", "events", "subscriptions", "payments"]


def load_data():

    # Connect to existing DuckDB database
    DB_PATH.parent.mkdir(parents=True, exist_ok=True)
    con = duckdb.connect(str(DB_PATH))

    try:
        for table_name in TABLES:

            csv_path = DATA_DIR / f"{table_name}.csv"

            if not csv_path.exists():
                raise FileNotFoundError(
                    f"CSV file not found: {csv_path}"
                )

            con.execute(f"""
                CREATE OR REPLACE TABLE {table_name} AS
                SELECT *
                FROM read_csv_auto(?)
            """, [str(csv_path)])

            row_count = con.execute(
                f"SELECT COUNT(*) FROM {table_name}"
            ).fetchone()[0]

            print(f"Loaded {table_name}: {row_count} rows")

        print("Data ingestion completed successfully.")

    finally:
        con.close()


if __name__ == "__main__":
    load_data()
