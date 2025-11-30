FROM python:3.9-slim AS data-loader

WORKDIR /app

RUN pip install --no-cache-dir pandas>=1.5.0 clickhouse-driver>=0.2.0

COPY data/train.csv ./data/train.csv
COPY load_data.py .
COPY ddl.sql .

CMD ["python", "load_data.py"]

FROM python:3.9-slim AS dbt-runner

WORKDIR /app

RUN apt-get update
RUN apt-get install -y git
RUN apt-get install -y make
RUN rm -rf /var/lib/apt/lists/*

COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY dbt/ .

RUN dbt --no-version-check deps

CMD ["dbt", "run"]