# ERPNext

A production-ready deployment of [ERPNext](https://erpnext.com/) (by Frappe), containerized with Docker Compose. It runs the full stack — backend, frontend, WebSocket (Socket.IO), message-queue workers and a scheduler — alongside MariaDB and Redis.

## Features

- **Single-pane-of-glass stack**: all ERPNext services (backend, frontend, WebSocket, queue workers, scheduler) orchestrated from a single `docker-compose.yml`.
- **Split Redis**: Redis is divided into a cache and a dedicated queue, matching ERPNext's operational requirements.
- **MariaDB**: production MariaDB 10.6 configured with `utf8mb4` charset and `utf8mb4_unicode_ci` collation.
- **Health checks**: database and infrastructure services are health-checked before the app connects.
- **Data persistence**: volumes persist databases, Redis, sites and logs across restarts.

## Architecture

The deployment consists of the following services:

| Service | Purpose |
|---------|---------|
| `configurator` | Applies the site configuration (DB host/port, Redis cache/queue, Socket.IO settings) during first boot. |
| `backend` | ERPNext backend application. |
| `frontend` | Nginx frontend exposing the UI on port `8080`. |
| `websocket` | Socket.IO server handling real-time (WebSocket) connections. |
| `queue-short` | Background worker processing the `short` and `default` queues. |
| `queue-long` | Background worker processing `long`, `default` and `short` queues with a 1500s timeout. |
| `scheduler` | Frappe scheduler service. |
| `db` | MariaDB 10.6 database server. |
| `redis-cache` | Redis cache server. |
| `redis-queue` | Redis message-queue server. |

## Prerequisites

- **Docker** Engine
- **Docker Compose v2**
- A **strong, unique password** for the MariaDB root user (set via the environment variable).

## Configuration

Configuration is managed through environment variables in the [`.env`](./.env) file.

### `.env`

```dotenv
# ERPNext version
ERPNEXT_VERSION=latest

# Site configuration
SITE_NAME=erp.example.com

# MariaDB root password
DB_PASSWORD=CHANGE_TO_A_STRONG_PASSWORD
```

> **Security note:** `.env` contains database credentials. Never commit it to version control. Keep it local and rotate the password before deploying to production.

> **Before deploying**, replace `CHANGE_TO_A_STRONG_PASSWORD` with a strong, unique password.

## Running the Deployment

```bash
# Start all services
docker compose up -d
```

Verify the database is ready:

```bash
docker compose up -d db
```

## Accessing the Application

| Component | URL |
|-----------|-----|
| Frontend (UI) | `http://localhost:8080` |
| Backend API | `http://localhost:8000` |
| WebSocket | `ws://localhost:9000` |

## Updating

```bash
# Pull the latest images
docker compose pull

# Apply updates (the configurator runs on first boot to set site config)
docker compose up -d --build
```

## Stopping & Clearing Volumes

```bash
# Stop all services
docker compose down

# Remove volume data (DB, Redis, sites, logs)
docker compose down -v
```

> `docker compose down -v` permanently deletes persistent volume data. Do this only when re-deploying after significant configuration changes.

## Project Structure

```
erpnext/
├── .env                  # Environment variables (ERPNext version, site name, DB password)
├── docker-compose.yml    # Docker Compose orchestration of all services
├── mariadb-client.cnf    # MariaDB client configuration
├── README.md             # This file
└── .history/             # Temporary backup of configuration changes
```

## Notes

- The default `SITE_NAME` (`erp.example.com`) is a placeholder. Configure it in `.env` for the production site.
- The default `ERPNEXT_VERSION` is `latest`. Pin a stable version in `ERPNEXT_VERSION` for reproducible deployments.
- The `configurator` service runs automatically on first boot to set up site-specific `bench` settings.
