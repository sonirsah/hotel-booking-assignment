# Hotel Booking Platform: Database and AWS Infrastructure

[![CI](https://github.com/sonirsah/hotel-booking-assignment/actions/workflows/ci.yml/badge.svg)](https://github.com/sonirsah/hotel-booking-assignment/actions/workflows/ci.yml)

[![CI](https://github.com/sonirsah/hotel-booking-assignment/actions/workflows/ci.yml/badge.svg)](https://github.com/sonirsah/hotel-booking-assignment/actions/workflows/ci.yml)

A small, production-style setup for a hotel booking data layer:

- **PostgreSQL schema, indexes and seed data**, run locally with Docker Compose.
- **Backup and restore scripts** with optional upload to S3.
- **Terraform** for AWS: VPC with public and private subnets, a private encrypted RDS PostgreSQL instance, an ECS cluster, and an encrypted S3 bucket for database backups.
- **GitHub Actions CI** that validates Terraform and tests the database scripts on every pull request.

## Architecture

```mermaid
flowchart LR
    subgraph AWS["AWS region (ap-south-1)"]
        subgraph VPC["VPC (per environment)"]
            subgraph Public["Public subnets (2 AZs)"]
                NAT["NAT gateway (optional)"]
            end
            subgraph Private["Private subnets (2 AZs)"]
                ECS["ECS cluster"]
                RDS[("RDS PostgreSQL 16<br/>encrypted, not public")]
            end
        end
        SM["Secrets Manager<br/>(generated DB password)"]
        S3[("S3 backup bucket<br/>versioned, encrypted, lifecycle")]
        CW["CloudWatch alarms<br/>CPU and free storage"]
    end
    ECS --> RDS
    RDS -.-> SM
    RDS -.-> CW
    Scripts["scripts/backup.sh"] --> S3
```

| Layer | What is built |
| --- | --- |
| Network | VPC, 2 public and 2 private subnets across 2 AZs, internet gateway, optional NAT gateway |
| Database | RDS PostgreSQL 16 in private subnets, storage encryption, storage autoscaling, security group limited to the VPC, CloudWatch log exports and alarms |
| Secrets | Master password generated and stored by AWS (`manage_master_user_password`), so no password exists in code or state |
| Compute | ECS cluster with Container Insights enabled |
| Backups | S3 bucket with versioning, encryption, public access block, TLS-only policy and expiry rules |

## Repository layout

```text
.
├── database/
│   ├── migrations/      # schema and indexes (run in filename order)
│   └── seeds/           # 100 random bookings plus one event each
├── infra/
│   ├── envs/dev|prod/   # environment roots (own VPC range and sizing)
│   └── modules/         # network, rds, ecs, backup_bucket
├── scripts/             # backup.sh and restore.sh
├── .github/workflows/   # CI
├── docker-compose.yml
└── Makefile
```

## Run the database locally

Requires Docker.

```bash
docker compose up -d --wait        # starts PostgreSQL 16, applies migrations automatically
make seed                          # loads 100 bookings and their events
make verify                        # prints row counts
```

Credentials default to a local-only `postgres/postgres`. Copy `.env.example` to `.env` to change them.

### Schema notes

- `hotel_bookings` has UUID keys with defaults, `CHECK` constraints (`amount >= 0`, valid `status`, `checkout_date > checkin_date`) and `TIMESTAMPTZ` timestamps.
- `booking_events` references `hotel_bookings` with a foreign key (`ON DELETE CASCADE`) and stores a `JSONB` payload.
- The composite index `(city, created_at, org_id, status)` serves queries that filter by city and a created-at range. If your dominant query filters by organisation first, put `org_id` first instead.

## Backup and restore

```bash
./scripts/backup.sh                                      # writes backups/hotel_db_<timestamp>.sql.gz
BACKUP_S3_BUCKET=<bucket> ./scripts/backup.sh            # also uploads to S3 (SSE enabled)
./scripts/restore.sh backups/hotel_db_<timestamp>.sql.gz # asks before dropping the database
./scripts/restore.sh --yes <file>                        # non-interactive
```

The scripts use standard `PG*` variables, stop on the first error (`set -euo pipefail`), prune local backups older than `BACKUP_RETENTION_DAYS` (default 7), and accept `.sql` or `.sql.gz` files.

## Terraform

Each environment is an independent root module with its own state.

| | dev | prod |
| --- | --- | --- |
| VPC CIDR | `10.0.0.0/16` | `10.10.0.0/16` |
| NAT gateway | off (saves cost) | on |
| RDS class | `db.t3.micro` | `db.t3.medium` |
| Multi-AZ | no | yes |
| Backup retention | 1 day | 14 days |
| Deletion protection | off | on, with final snapshot |
| Backup bucket expiry | 7 days | 90 days |

```bash
cd infra/envs/dev
terraform init -backend=false     # validate without AWS credentials
terraform validate

# With AWS credentials:
terraform init
terraform plan
```

A commented S3 backend block is included in each `versions.tf`. Enable it once a state bucket and lock table exist.

> The configuration is formatted, initialised and validated in CI. It has not been applied to a live AWS account as part of this repository, so review the plan and costs (RDS, NAT gateway) before applying.

## CI

`.github/workflows/ci.yml` runs on every pull request and push to `main`:

1. **Terraform**: `fmt -check`, `init -backend=false` and `validate` for `dev` and `prod`.
2. **Database**: starts PostgreSQL 16, applies every migration, loads the seed, checks row counts, then runs a backup and restore round trip and compares counts.
3. **ShellCheck**: lints the scripts.

## Design decisions

- **No secrets in code.** The RDS password is generated by AWS and kept in Secrets Manager. Local compose credentials are defaults overridable through `.env`.
- **Private by default.** The database has no public access and only accepts traffic from inside the VPC.
- **Environment parity with different sizing.** Dev and prod use the same modules with different inputs.
- **Safe operations.** Restore asks for confirmation, and both scripts fail fast on errors.

## Possible next steps

- Deploy an application as an ECS Fargate service behind an Application Load Balancer.
- Add an SNS topic and pass it to the RDS alarms through `alarm_actions`.
- Move Terraform state to S3 with locking and add a `plan` job using GitHub OIDC.
- Add security scanning (for example Checkov or Trivy) to CI.
