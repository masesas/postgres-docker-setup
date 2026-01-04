# PostgreSQL (PostGIS) Docker Setup

## Purpose ✅
This repository provides a Dockerized PostgreSQL 16 instance with PostGIS enabled to serve as a reproducible development/testing database. It includes an initialization script that creates databases listed in `LIST_DB` and runs SQL migration files from `./migrations`.

---

## Quick start (3 steps) ⚡
1. Copy example env and adjust values:

   ```bash
   cp .env.example .env
   # Edit .env and set LIST_DB (e.g. LIST_DB=oto_rent or LIST_DB=db1;db2)
   ```

2. Start the stack:

   ```bash
   ./build.sh
   # or
   docker compose up -d
   ```

3. Check container status and logs:

   ```bash
   docker compose ps
   docker compose logs -f postgres-16-postgis
   ```

---

## Details & behavior 🔧
- Service name: `postgres-16-postgis` (see `docker-compose.yml`).
- Configuration file: `./postgresql.conf` is mounted into the container.
- Persistent data: `./data` → `/var/lib/postgresql/data` (keep the folder for persistence).
- Init script: `./init/00-init.sh` reads `LIST_DB` (semicolon-separated), creates missing DBs, and runs every `*.sql` in `/migrations` against each DB.
- Example env (`.env`):

  ```env
  POSTGRES_USER=postgres
  POSTGRES_PASSWORD=postgres
  TZ=Asia/Jakarta
  LIST_DB=oto_rent
  ```

- Healthcheck uses: `pg_isready -U postgres -d postgres`.

---

## Running migrations
- Place `*.sql` files into `./migrations`.
- Migrations run automatically during initialization for each DB in `LIST_DB`.
- If you modify migrations after DBs are created, either:
  - Run the SQL manually via:
    ```bash
    docker compose exec postgres-16-postgis psql -U $POSTGRES_USER -d <db_name> -f /migrations/<file>.sql
    ```
  - Or remove `./data` (or the DB) and restart to re-run init scripts (this will remove persisted data).

---

## Useful commands
- Start: `./build.sh` or `docker compose up -d`
- Stop: `docker compose down`
- Remove (careful - removes image/container): `./destroy.sh` (note: `destroy.sh` uses legacy container name `postgres16-postgis`)
- Restart: `./restart.sh`
- Connect with psql:
  ```bash
  docker compose exec postgres-16-postgis psql -U $POSTGRES_USER -d <db_name>
  ```

---

## Troubleshooting & tips ⚠️
- Permission issues on `./data`: ensure Docker has filesystem permissions to read/write the directory.
- Port conflict: service uses host port `5432` — make sure it's free.
- Empty `migrations/` means nothing will run — add SQL files to run schema setup.
- Healthcheck failing: inspect `docker compose logs` for errors or missing env vars (particularly `LIST_DB`).
- To fully reset, stop the stack and remove `./data` then `docker compose up -d`.

---

If you'd like, I can also add a short CONTRIBUTING or MIGRATIONS guide with examples for common schema changes. ✨
