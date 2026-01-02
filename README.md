# Skip-Tracing V2

A production-grade **KYC / Skip-Tracing / Identity Enrichment** platform using **Go (Backend)**, **Flask (Frontend)**, and **PostgreSQL**.

## 📋 Table of Contents

- [Architecture](#architecture)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Environment Variables](#environment-variables)
- [Local Development](#local-development)
- [Docker Deployment](#docker-deployment)
- [Database Migrations](#database-migrations)
- [Makefile Commands](#makefile-commands)
- [API Reference](#api-reference)
- [Troubleshooting](#troubleshooting)

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Skip-Tracing V2                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌─────────────┐     ┌─────────────┐     ┌─────────────────┐   │
│  │   Flask     │────▶│   Go API    │────▶│   PostgreSQL    │   │
│  │  Frontend   │     │   Backend   │     │    Database     │   │
│  │  :5000      │     │   :8080     │     │    :5432        │   │
│  └─────────────┘     └─────────────┘     └─────────────────┘   │
│                                                                 │
│  Features:                                                      │
│  • Mobile to LPG         • Mobile to UPI                       │
│  • Mobile to Prefill     • PAN to Mobile                       │
│  • Mobile to Employment  • Mobile to Address                   │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

### Components

| Component | Technology | Port | Description |
|-----------|------------|------|-------------|
| **Backend** | Go 1.23+ | 8080 | REST API microservice |
| **Frontend** | Flask/Python | 5000 | Web UI with Jinja2 templates |
| **Database** | PostgreSQL 16 | 5432 | Data persistence |

---

## 📦 Prerequisites

### For Local Development
- Go 1.20+
- Python 3.8+
- PostgreSQL 14+
- Make

### For Docker Development
- Docker 20.10+
- Docker Compose 2.0+

---

## 🚀 Quick Start

### Option 1: Docker (Recommended)

```bash
# Clone and navigate
cd skip-tracing-v2

# Copy environment file
cp .env.example .env

# Start all services
make up

# Run migrations and seed data
make migrate

# Check health
make health
```

The backend will be available at `http://localhost:8080`.

### Option 2: Local Development

```bash
# Start PostgreSQL (ensure it's running)

# Copy environment file
cp .env.example .env

# Edit .env with your local database credentials
vim .env

# Install Go dependencies
cd go-app && go mod tidy && cd ..

# Run migrations locally
make migrate-local

# Start the backend
make run
```

---

## ⚙️ Environment Variables

Create a `.env` file in the project root (copy from `.env.example`):

```bash
# Database Configuration
DB_HOST=localhost          # Use 'postgres' in Docker
DB_PORT=5432               # PostgreSQL port
DB_USER=kyc                # Database username
DB_PASSWORD=root           # Database password
DB_NAME=kyc                # Database name
DB_SSLMODE=disable         # SSL mode (disable/require/verify-full)

# Application Configuration
APP_PORT=8080              # Go backend port
```

### Environment Loading

| Environment | How Loaded |
|-------------|------------|
| **Local** | Auto-loaded from `.env` file via [godotenv](https://github.com/joho/godotenv) |
| **Docker** | Loaded via `docker-compose.yml` with fallback defaults |

---

## 💻 Local Development

### Without Docker

1. **Install PostgreSQL** and create a database:
   ```bash
   createdb kyc
   ```

2. **Configure environment**:
   ```bash
   cp .env.example .env
   # Edit .env with your credentials
   ```

3. **Install dependencies**:
   ```bash
   cd go-app
   go mod tidy
   ```

4. **Run migrations**:
   ```bash
   make migrate-local
   ```

5. **Start the server**:
   ```bash
   make run
   ```

### With Docker

```bash
# Start services
make up

# View logs
make logs

# Run migrations
make migrate

# Stop services
make down
```

---

## 🐳 Docker Deployment

### Architecture

```yaml
services:
  postgres:    # PostgreSQL 16 Alpine
    - Persistent volume for data
    - Health checks enabled
    
  backend:     # Go application
    - Multi-stage build (minimal image ~15MB)
    - Non-root user for security
    - Built-in health checks
    - Waits for DB readiness
```

### Commands

```bash
# Build Docker image
make docker

# Start all services (detached)
make up

# View running containers
make ps

# Tail all logs
make logs

# Stop services
make down

# Stop and remove volumes (⚠️ destroys data)
make down-v

# Rebuild and restart
make rebuild
```

### Accessing Containers

```bash
# Open shell in backend container
make shell-backend

# Open psql shell in database
make shell-db
```

---

## 🗄️ Database Migrations

Migrations are managed using [golang-migrate](https://github.com/golang-migrate/migrate).

### Migration Files

Located in `go-app/migrations/`:

| File | Description |
|------|-------------|
| `000001_initial_schema.up.sql` | Create all tables |
| `000001_initial_schema.down.sql` | Drop all tables |
| `000002_seed_data.up.sql` | Insert sample data |
| `000002_seed_data.down.sql` | Remove sample data |

### Commands

```bash
# Run all pending migrations (Docker)
make migrate

# Run all pending migrations (Local)
make migrate-local

# Rollback last migration (Docker)
make migrate-down

# Rollback last migration (Local)
make migrate-down-local

# Check current version
make migrate-version

# Create new migration
make migrate-create NAME=add_new_feature

# Force a specific version (recovery)
make migrate-force V=1
```

### DSN Pattern

The database connection uses:
```
postgres://user:password@host:port/dbname?sslmode=disable
```

---

## 🛠️ Makefile Commands

Run `make help` for all available commands:

| Command | Description |
|---------|-------------|
| **Development** ||
| `make build` | Build Go binary locally |
| `make run` | Run Go app locally |
| `make test` | Run Go tests |
| `make lint` | Run golangci-lint |
| `make fmt` | Format Go code |
| **Docker** ||
| `make docker` | Build Docker image |
| `make up` | Start all services |
| `make down` | Stop all services |
| `make logs` | Tail all logs |
| `make rebuild` | Rebuild and restart |
| `make ps` | Show running containers |
| **Database** ||
| `make migrate` | Run migrations (Docker) |
| `make migrate-local` | Run migrations (Local) |
| `make migrate-down` | Rollback migration |
| `make seed` | Seed database |
| **Utilities** ||
| `make health` | Check service health |
| `make shell-backend` | Shell into backend |
| `make shell-db` | Open psql shell |
| `make clean` | Clean build artifacts |

---

## 📡 API Reference

### Health Check
```bash
GET /health
# Response: OK (200)
```

### Feature APIs

All feature APIs require:
```json
{
  "mobile": "9999999990",
  "consent": true
}
```

| Endpoint | Description |
|----------|-------------|
| `POST /api/mobile/lpg` | LPG connection details |
| `POST /api/mobile/prefill` | Credit profile data |
| `POST /api/mobile/employment` | Employment/UAN details |
| `POST /api/mobile/address` | Linked addresses |
| `POST /api/mobile/upi` | UPI & banking details |
| `POST /api/pan/mobile` | PAN to mobile lookup |

### Example Request

```bash
curl -X POST http://localhost:8080/api/mobile/lpg \
  -H "Content-Type: application/json" \
  -d '{"mobile": "9999999990", "consent": true}'
```

---

## 🔧 Troubleshooting

### Common Issues

#### 1. Container fails to start
```bash
# Check logs
make logs-backend

# Verify database is ready
make logs-db
```

#### 2. Database connection refused
```bash
# Ensure postgres is running and healthy
docker exec skiptracing-db pg_isready -U kyc

# Check network
docker network inspect skip-tracing-v2_skiptracing-network
```

#### 3. Migration dirty state
```bash
# Force to a specific version
make migrate-force V=1

# Then run migrations again
make migrate
```

#### 4. Port already in use
```bash
# Check what's using the port
lsof -i :8080

# Use a different port in .env
APP_PORT=8081
```

#### 5. Permission denied in container
The container runs as non-root user `appuser`. If you need root:
```bash
docker exec -u root -it skiptracing-backend sh
```

### Verifying Setup

```bash
# 1. Check all services are healthy
make health

# 2. Test the API
curl http://localhost:8080/health

# 3. Test database connection
make shell-db
\dt  # List tables
```

---

## 📁 Project Structure

```
skip-tracing-v2/
├── .env.example          # Environment template
├── .gitignore            # Git ignore rules
├── docker-compose.yml    # Docker Compose config
├── Makefile              # Build automation
├── README.md             # This file
├── go-app/               # Go Backend
│   ├── Dockerfile        # Multi-stage Docker build
│   ├── main.go           # Application entry point
│   ├── go.mod            # Go module definition
│   ├── go.sum            # Dependency checksums
│   ├── config/           # Configuration loading
│   │   └── config.go     # Environment variable loading
│   ├── db/               # Database layer
│   │   ├── db.go         # Connection management
│   │   ├── models.go     # Data models
│   │   ├── schema.sql    # Legacy schema (use migrations)
│   │   └── seed.sql      # Legacy seed (use migrations)
│   ├── migrations/       # Database migrations
│   │   ├── 000001_*.sql  # Initial schema
│   │   └── 000002_*.sql  # Seed data
│   ├── admin/            # Admin API handlers
│   ├── audit/            # Audit logging
│   ├── common/           # Shared utilities
│   └── features/         # Feature modules
└── flask-app/            # Flask Frontend
    └── ...
```

---

## 📄 License

Private/Internal Use Only.
