.PHONY: up down load-data dbt-run dbt-test dbt-docs clean full-cycle

up:
	docker-compose up -d clickhouse
	@echo "Инициализация ClickHouse..."
	@sleep 30

down:
	docker-compose down

load-data:
	docker-compose run --rm data-loader

dbt-run:
	docker-compose run --rm dbt-runner dbt run

dbt-test:
	docker-compose run --rm dbt-runner dbt test --exclude tag:temp

dbt-docs:
	docker-compose run --rm -p 8080:8080 dbt-runner bash -c "dbt docs generate && dbt docs serve --port 8080"

clean:
	docker-compose down -v
	docker system prune -f

full-cycle: down up load-data dbt-run dbt-test