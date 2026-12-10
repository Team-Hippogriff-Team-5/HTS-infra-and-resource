# HTS-infra — Setup & Database Infrastructure

Infrastructure scripts for setting up the **MCH Smart Porter** development environment and running the **PostgreSQL 16** database via Docker.

## Folder Structure

```
HTS-infra/
├── requirement_setup/     # Prerequisite installers (Node.js, Docker, Git, dependencies)
│   ├── setup-mac.sh
│   ├── setup-windows.bat
│   └── setup-windows.ps1
└── docker_setup/          # PostgreSQL 16 database container only
    ├── docker-compose.yml
    ├── .env.example
    ├── start-db-mac.sh
    ├── stop-db-mac.sh
    ├── start-db-windows.bat
    └── stop-db-windows.bat
```

## 1. Install Prerequisites (`requirement_setup/`)
- **macOS:**
  ```bash
  cd HTS-infra/requirement_setup
  ./setup-mac.sh
  ```
- **Windows:** Run `setup-windows.bat` or `setup-windows.ps1`.

## 2. Start / Stop PostgreSQL Database (`docker_setup/`)
- **macOS:**
  ```bash
  cd HTS-infra/docker_setup
  ./start-db-mac.sh
  ./stop-db-mac.sh
  ```
- **Windows:** Run `start-db-windows.bat` / `stop-db-windows.bat`.

## Default PostgreSQL Credentials
| Setting | Value |
| :--- | :--- |
| **Container** | `hts-postgres` |
| **Host / Port** | `localhost:5432` |
| **Database** | `patient_logistics` |
| **Username** | `postgres` |
| **Password** | `postgres` |
| **Connection URL** | `postgresql://postgres:postgres@localhost:5432/patient_logistics?schema=public` |
