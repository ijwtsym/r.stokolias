DB ?= r.stokolias
PSQL = docker compose exec -T db psql -U postgres -v ON_ERROR_STOP=1

.PHONY: db dump check explain

db:
	docker compose up -d --wait
	$(PSQL) -d postgres -c 'drop database if exists "$(DB)"'
	$(PSQL) -d postgres -c 'create database "$(DB)" encoding '"'"'UTF8'"'"' template template0'
	$(PSQL) -d "$(DB)" -f /sql/db/schema.sql
	$(PSQL) -d "$(DB)" -f /sql/db/seed.sql

dump:
	docker compose exec -T db pg_dump -U postgres --no-owner --no-privileges --clean --if-exists --create -d "$(DB)" > $(DB).sql

check:
	@for f in queries/*.sql; do echo "== $$f"; $(PSQL) -d "$(DB)" -f /sql/$$f || exit 1; done

explain:
	$(PSQL) -d "$(DB)" -c "explain (analyze, buffers) select name, category, built_year from landmark where is_unesco and built_year < 1600 order by built_year, name"
