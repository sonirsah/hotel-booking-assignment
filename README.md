# Hotel Booking Assignment

## Start Database

docker compose up -d

## Run Seeds

docker exec -i hotel-postgres psql -U postgres -d hotel_db < database/seeds/seed.sql

## Verify Records

SELECT COUNT(*) FROM hotel_bookings;

## Backup

./scripts/backup.sh

## Restore

./scripts/restore.sh backups/file.sql

## Terraform

cd infra/envs/dev

terraform init

terraform validate

terraform plan# hotel-booking-assignment
