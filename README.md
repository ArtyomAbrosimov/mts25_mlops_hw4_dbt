# Анализ транзакций с использованием dbt и ClickHouse

Система для анализа фродовых транзакций с построением аналитических витрин
на основе `dbt-core` и `dbt-clickhouse` версии 1.8.0

## 🏗️ Архитектура

Компоненты системы:

1. **`clickhouse`**:
    * Хранит данные транзакций
    * Имеет оптимизированную структуру с партиционированием

2. **`data-loader`**:
    * Загружает данные из CSV файла в ClickHouse
    * Выполняет предварительную обработку данных

3. **`dbt`**:
    * Преобразует сырые данные в аналитические витрины
    * Выполняет тестирование качества данных

## Аналитические витрины

- **mart_daily_state_metrics** - Дневные метрики по штатам
- **mart_fraud_by_category** - Анализ фрода по категориям
- **mart_fraud_by_state** - Географический анализ фрода
- **mart_customer_risk_profile** - Профили риска клиентов
- **mart_hourly_fraud_pattern** - Временные паттерны фрода
- **mart_merchant_analytics** - Аналитика по мерчантам

## Ключевые особенности

_По ссылкам можно найти требуемые данные_

- **Слоистая архитектура**: raw (source) → staging → marts
- **6 витрин** для анализа фрода
- **Макросы** для повторного использования логики
- **Документация:** метаданные таблиц, [cхема DAG](dbt/dag_screenshot.png)
- **[Автоматическое тестирование](dbt/test_logs.log)** данных и моделей, юнит-тесты
- **Дополнительные библиотеки** `dbt_utils`, `dbt_date`, `dbt_expectations` для расширения функционала
- **[SQL-линтинг](dbt/.sqlfluff)** и [пре-коммит хуки](dbt/.pre-commit-config.yaml)
- **Makefile** для быстрых команд

## 🚀 Быстрый старт

### Требования

- Docker 20.10+
- Docker Compose 2.0+

### Запуск

Поместите файл `train.csv` в директорию `data`

**Выполните полный цикл** загрузки, обработки и тестирования:

```bash
make full-cycle
```

**Или по шагам:**

1. Запуск инфраструктуры:
   ```bash
   make up
   ```
2. Загрузка данных:
   ```bash
   make load-data
   ```
3. Построение моделей:
   ```bash
   make dbt-run
   ```
4. Запуск тестов:
   ```bash
   make dbt-test
   ```
5. Генерация документации:
   ```bash
   make dbt-docs
   ```
6. Сворачивание инфраструктуры:
   ```bash
   make down
   ```

## Структура проекта

```text
.
├── data/                    
├── dbt/
│   ├── macros/
│   │   └── amount_bucket.sql
│   ├── models/
│   │   ├── marts/
│   │   │   ├── mart_customer_risk_profile.sql
│   │   │   ├── mart_daily_state_metrics.sql
│   │   │   ├── mart_fraud_by_category.sql
│   │   │   ├── mart_fraud_by_state.sql
│   │   │   ├── mart_hourly_fraud_pattern.sql
│   │   │   ├── mart_merchant_analytics.sql
│   │   │   └── schema.yml
│   │   ├── staging/
│   │   │   ├── stg_transactions.sql
│   │   │   └── stg_transactions.yml
│   │   └── sources.yml
│   ├── tests/
│   │   ├── assert_fraud_rate_bounds.sql
│   │   ├── assert_no_negative_amounts.sql
│   │   └── assert_risk_segments_valid.sql
│   ├── .pre-commit-config.yaml
│   ├── .sqlfluff
│   ├── dag_screenshot.png
│   ├── dbt_project.yml
│   ├── packages.yml
│   ├── profiles.yml
│   └── test_logs.log
├── .gitignore
├── ddl.sql
├── docker-compose.yml
├── Dockerfile
├── load_data.py
├── Makefile
├── README.md
└── requirements.txt
```