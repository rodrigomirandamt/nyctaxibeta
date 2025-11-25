FROM apache/airflow:2.7.3

USER root

# Instalar git (útil se o dbt precisar baixar pacotes do git)
RUN apt-get update && \
    apt-get install -y git && \
    apt-get clean

USER airflow

# Instalar o adaptador do BigQuery para dbt
RUN pip install --no-cache-dir dbt-bigquery==1.7.0

