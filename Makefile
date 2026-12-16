.PHONY: up down restart logs validate clean

up:
	docker compose up -d

down:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs --tail=100

validate:
	./scripts/validate-lab.sh

clean:
	docker compose down --volumes
