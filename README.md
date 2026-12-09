# Авторынок

Учебный проект по дисциплине «Базы данных» на PostgreSQL. База хранит сведения о новых и подержанных автомобилях, автосалонах, ценах и продажах.

## Запуск

Требуется Docker с поддержкой `docker compose`.

```bash
cp .env.example .env
docker compose up -d
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /app/db/deploy.sql'
```

Полный сброс базы перед повторным развёртыванием:

```bash
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /app/db/reset.sql'
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /app/db/deploy.sql'
```

Проверка схемы, объёма данных и функциональности участника 1:

```bash
docker compose exec postgres sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f /app/tests/001_schema_tests.sql'
```

Остановка PostgreSQL:

```bash
docker compose down
```

## ER-диаграмма

![ER-диаграмма](docs/er-diagram.svg)

Редактируемый исходник находится в `docs/er-diagram.dot`.
