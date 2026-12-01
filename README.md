# Достопримечательности России (курсовая по БД)

Автор: Стоколяс Родион Андреевич, группа 25.Б06-пу, СПбГУ, факультет ПМ-ПУ.
Преподаватель: Митрофанов Е. П.

PostgreSQL 18. Семь таблиц: city, landmark, ticket, tour, tour_landmark, review, departure.
Имя базы: `r.stokolias`.

## Быстрый старт

    make db       # поднять PostgreSQL в Docker и загрузить схему и данные
    make check    # выполнить все 10 запросов
    make dump     # выгрузить дамп r.stokolias.sql через pg_dump

Без Docker:

    psql -v ON_ERROR_STOP=1 -f r.stokolias.sql postgres

## Состав

- db/schema.sql — таблицы, ограничения, индексы
- db/seed.sql — тестовые данные
- queries/ — 10 запросов (4 простых, 3 средних, 3 сложных)
- docs/er.mmd, docs/er.jpg — ER-диаграмма
- docs/explain.txt — планы EXPLAIN (ANALYZE, BUFFERS)
- docs/report.pdf — отчёт
- r.stokolias.sql — итоговый дамп
