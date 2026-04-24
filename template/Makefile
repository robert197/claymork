# =============================================================================
# {{PROJECT_NAME}} Developer CLI
# All commands run inside Docker containers.
# =============================================================================

.PHONY: up down build restart clean migrate makemigrations shell dbshell \
        createsuperuser seed logs manage test lint e2e validate bootstrap

up:
	docker compose up -d

down:
	docker compose down

build:
	docker compose build

restart:
	docker compose restart

clean:
	docker compose down -v

migrate:
	docker compose exec web python manage.py migrate

makemigrations:
	docker compose exec web python manage.py makemigrations

shell:
	docker compose exec web python manage.py shell

dbshell:
	docker compose exec web python manage.py dbshell

createsuperuser:
	docker compose exec web python manage.py createsuperuser

seed:
	docker compose exec web python manage.py loaddata {{DJANGO_APP}}/fixtures/initial.json

logs:
	docker compose logs -f --tail=200

manage:
	docker compose exec web python manage.py $(CMD)

test:
	docker compose exec web pytest $(ARGS)

lint:
	docker compose exec web ruff check .
	docker compose exec web ruff format --check .
	docker compose exec web djlint templates/ --check

e2e:
	docker compose exec web pytest tests/e2e $(ARGS)

validate: lint test
	docker compose exec web python manage.py check

bootstrap:
	@echo "bootstrap is project-specific — implement once Dockerfile + docker-compose.yml land"
