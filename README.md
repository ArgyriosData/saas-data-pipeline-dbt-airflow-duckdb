# SaaS Data Pipeline: dbt, Airflow & DuckDB

An end-to-end SaaS analytics pipeline combining data ingestion, SQL transformations, analytics and machine learning.

## Tech Stack

- **Python:** Data ingestion and ML predictions
- **DuckDB:** Analytical database
- **dbt:** Data transformation and data modelling
- **Apache Airflow:** Pipeline orchestration
- **Pandas & scikit-learn:** Data processing and machine learning

## Pipeline Workflow

Apache Airflow orchestrates the complete pipeline:

1. **Data Ingestion:** Load users, events, subscriptions and payments data from CSV files into DuckDB using Python.
2. **Data Transformation:** Execute dbt models to build staging tables and analytical marts.
3. **Data Testing:** Run dbt tests to validate the transformed data.
4. **Machine Learning:** Generate subscription predictions using a trained classification model and store the results in DuckDB.

The Airflow DAG defines the task dependencies and execution order, ensuring each stage runs after the previous one completes.

## Analytics

The dbt models cover:

- User activation and monthly active users
- Revenue metrics and monthly performance
- Customer lifetime value (LTV)
- Customer and revenue churn
- Subscription prediction dataset

## Project Structure

- `data/` – Source CSV datasets
- `database/` – DuckDB database (generated during ingestion)
- `dbt_project/` – dbt models and configuration
- `dags/` – Airflow DAG
- `scripts/` – Data ingestion and ML prediction scripts
- `subscription_model.pkl` – Trained classification model

## Purpose

This project demonstrates practical experience with analytical data pipelines, SQL-based transformations, workflow orchestration and machine learning integration.
