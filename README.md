# SkipTracingV2 Prototype

A production-grade KYC / Skip-Tracing / Identity Enrichment prototype using **Go (Backend)**, **Flask (Frontend)**, and **PostgreSQL**.

## Architecture

- **Backend (`go-app`)**: Go (Golang) microservices-ready structure.
  - REST APIs
  - Modular Feature Architecture (One feature = One module)
  - Generic Check Engine (JSONB payloads)
  - Audit Logging
- **Frontend (`flask-app`)**: Flask web application.
  - Jinja2 Templates + Bootstrap
  - Mobile-first responsive design
  - Proxies requests to Backend

## Prerequisites

- Go 1.20+
- Python 3.8+
- PostgreSQL
- `git`

## Setup

### 1. Database Setup

1. Create a PostgreSQL database (e.g., `kyc`).
2. Update the configuration in `backend/go-app/config/config.go` or use Environment Variables (`DB_USER`, `DB_PASSWORD`, `DB_NAME`, etc.).
3. Run the schema and seed scripts located in `backend/go-app/db/`:
   ```sql
   psql -d kyc -f backend/go-app/db/schema.sql
   psql -d kyc -f backend/go-app/db/seed.sql
   ```

### 2. Backend Setup (Go)

```bash
cd backend/go-app
go mod tidy
go run main.go
```
The backend runs on `http://localhost:8080`.

### 3. Frontend Setup (Flask)

```bash
cd backend/flask-app
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python3 app.py
```
The frontend runs on `http://localhost:5000`.

## Features

1. **Mobile to LPG**: View LPG connection details.
2. **Mobile to Prefill**: Rich profile data (Credit, PAN, Addresses).
3. **Mobile to Employment**: UAN and Employer details.
4. **Mobile to Address**: Linked addresses cache.
5. **Mobile to UPI**: UPI IDs and Banking details.
6. **PAN to Mobile**: Reverse lookup.

## Admin Management

- Access `Admin -> Manage LPG Data` to add/edit dummy LPG records.
- Generic Admin structure allows easy extension for other data types.

## Extensibility

- **New Features**: Add a new folder in `features/`, register in `main.go`. No existing code modification needed.
- **Frontend Replacement**: The Backend APIs are pure REST/JSON, allowing easy swap to Flutter or React.
