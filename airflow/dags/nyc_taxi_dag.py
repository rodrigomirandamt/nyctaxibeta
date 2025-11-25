from airflow import DAG
from airflow.operators.bash import BashOperator
from datetime import datetime, timedelta

default_args = {
    'owner': 'airflow',
    'depends_on_past': False,
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

with DAG(
    'dbt_taxi_pipeline',
    default_args=default_args,
    description='Pipeline simples dbt para NYC Taxi',
    schedule_interval='@daily',
    start_date=datetime(2024, 1, 1),
    catchup=False,
    tags=['dbt', 'taxi'],
) as dag:

    # 1. Instala dependências do dbt (pacotes)
    dbt_deps = BashOperator(
        task_id='dbt_deps',
        bash_command='cd /opt/airflow/dbt/taxi && dbt deps',
    )

    # 2. Carrega arquivos CSV (seeds) para o banco
    dbt_seed = BashOperator(
        task_id='dbt_seed',
        bash_command='cd /opt/airflow/dbt/taxi && dbt seed',
    )

    # 3. Roda os modelos (SQL)
    dbt_run = BashOperator(
        task_id='dbt_run',
        bash_command='cd /opt/airflow/dbt/taxi && dbt run',
    )

    # 4. Roda os testes de qualidade
    dbt_test = BashOperator(
        task_id='dbt_test',
        bash_command='cd /opt/airflow/dbt/taxi && dbt test',
    )

    # Define a ordem de execução
    dbt_deps >> dbt_seed >> dbt_run >> dbt_test

