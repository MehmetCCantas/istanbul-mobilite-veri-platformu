
"""
Uygulama 3 | Sayfa sayfa indirme: dinamik görevler ve yeniden deneme.
"""
import json
import math
import os
from pathlib import Path

import pendulum
from airflow.providers.standard.operators.bash import BashOperator
from airflow.sdk import DAG, Asset, task

KOK = os.environ["LAB_KOK"]
GECE = "{{ ds }}"
API = Path(KOK, "oturumlar/09/api")
SILVER = Asset("lake.silver.trafik_gece")

with DAG(
    dag_id="u9_3_sayfalar",
    schedule="10 3 * * *",
    start_date=pendulum.datetime(2024, 2, 6, tz="Europe/Istanbul"),
    end_date=pendulum.datetime(2024, 2, 12, 23, 59, tz="Europe/Istanbul"),
    catchup=False,
    max_active_runs=1,
    default_args={
        "cwd": KOK,
        "retries": 2,
        "retry_delay": pendulum.duration(seconds=15),
    },
):

    @task
    def sayfalar(ds=None):
        """API yanıtından sayfa listesini oluşturur."""
        ilk = json.loads(
            (API / f"{ds}_sayfa1.json").read_text(encoding="utf-8")
        )["result"]
        return list(range(1, math.ceil(ilk["total"] / ilk["limit"]) + 1))

    @task.bash
    def sayfa_indir(sayfa):
        """Tek bir sayfayı indirir."""
        return f"bash gece/indir.sh {GECE} {sayfa}"

    arsiv = BashOperator(
        task_id="arsiv",
        bash_command=f"bash gece/arsiv.sh {GECE}"
    )

    bronze = BashOperator(
        task_id="bronze",
        bash_command=f"bash gece/duckdb.sh gece/bronze.sql {GECE}"
    )

    kalite = BashOperator(
        task_id="kalite",
        bash_command=f"bash gece/duckdb.sh gece/kalite.sql {GECE}",
        retries=0
    )

    silver = BashOperator(
        task_id="silver",
        bash_command="dbt-core run --project-dir gece/dbt --select trafik_gece",
        outlets=[SILVER]
    )

    # ① Her sayfa ayrı bir görevle
    sayfa_listesi = sayfalar()
    indir = sayfa_indir.expand(sayfa=sayfa_listesi)

    indir >> [arsiv, bronze]
    bronze >> kalite >> silver
