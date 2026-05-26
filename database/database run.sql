# Set working directory
cd "~Documents/GitHub/IMOS ATF PROFILE/IMOS_database_new/docker/"

# Reset DB cleanly when necessary:
docker compose down -v
docker compose up -d

# Run db schema first
docker exec -i telemetry-postgres psql -U telemetry_user -d telemetry < schema.sql

