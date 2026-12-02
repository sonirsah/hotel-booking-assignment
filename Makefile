.PHONY: up down reset seed verify backup restore tf-fmt tf-validate

up:
	docker compose up -d --wait

down:
	docker compose down

# Remove the container and its volume, then start fresh (migrations re-run).
reset:
	docker compose down -v
	docker compose up -d --wait

seed:
	docker exec -i hotel-postgres psql -U postgres -d hotel_db -v ON_ERROR_STOP=1 < database/seeds/seed.sql

verify:
	docker exec -i hotel-postgres psql -U postgres -d hotel_db -c "SELECT COUNT(*) AS bookings FROM hotel_bookings;" -c "SELECT COUNT(*) AS events FROM booking_events;"

backup:
	./scripts/backup.sh

# Usage: make restore FILE=backups/hotel_db_YYYYMMDD_HHMMSS.sql.gz
restore:
	./scripts/restore.sh $(FILE)

tf-fmt:
	terraform fmt -recursive infra

tf-validate:
	cd infra/envs/dev && terraform init -backend=false -input=false && terraform validate
	cd infra/envs/prod && terraform init -backend=false -input=false && terraform validate
