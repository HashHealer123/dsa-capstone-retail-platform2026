# Retail Data Platform — DSA Capstone

An end-to-end data pipeline that extracts data from a transactional (OLTP) Postgres database, loads it into a warehouse, and transforms it into a clean star schema using dbt.

## Architecture
Source DB (Supabase PostgreSQL, schema: shop) <- read-only
        |
        | Extract + load: Airbyte (full + incremental)
        v
Warehouse: staging schema (raw copies of source tables)
        |
        | dbt (staging -> marts)
        v
Warehouse: analytics schema (star schema: facts and dimensions)
        |
        v
SQL analysis (5 business questions)


## Tech stack
- **Source**: Supabase-hosted PostgreSQL (`shop` schema)
- **Warehouse**: PostgreSQL running in Docker (`retail_dw`)
- **Extract & Load**: Airbyte
- **Transformation**: dbt
- **Environment**: WSL2 (Ubuntu 24.04) + Python virtual environment

## Warehouse ERD
See [docs/warehouse_erd.md](docs/warehouse_erd.md) for the full star schema diagram, grain definition, and design decisions.

## Setup

```bash
git clone https://github.com/HashHealer123/dsa-capstone-retail-platform2026.git
cd dsa-capstone-retail-platform2026
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env        # then fill in your real credentials
```

Start the warehouse database:
```bash
docker run -d \
  --name retail_dw \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=<your-warehouse-password> \
  -e POSTGRES_DB=retail_dw \
  -p 5432:5432 \
  -v retail_dw_data:/var/lib/postgresql/data \
  postgres:16
```

Apply the warehouse schema:
```bash
cat sql/warehouse_ddl.sql | docker exec -i retail_dw psql -U postgres -d retail_dw
```

Test the source connection:
```bash
python src/test_connection.py
```

## Environment setup log / troubleshooting
See [docs/setup_log.md](docs/setup_log.md) for a detailed log of environment setup steps and issues encountered (WSL2, Docker, virtualization, credentials).

## Project status
- [x] Part A: Project setup
- [x] Part B: Data model (star schema + ERD)
- [ ] Part C: Extract and load (Airbyte)
- [ ] Part D: Transformations with dbt
- [ ] Part E: SQL analysis
