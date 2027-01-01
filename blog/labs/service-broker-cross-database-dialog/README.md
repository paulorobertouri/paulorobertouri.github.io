# Lab: Service Broker Cross-Database Request and Response Dialog

![Service Broker dialog flow](./images/001-service-broker-monologue-in-docker-dialog-lab.svg)

Self-contained SQL Server 2022 lab demonstrating a request and response conversation across `SfhInitiator` and `SfhTarget` databases with XML-validated message types, equivalent contracts, queues, services, and cleanup.

## Prerequisites

- Docker Desktop (Windows/macOS) or Docker Engine with Docker Compose v2 (Linux)
- Node.js 20 or newer (uses built-ins only; no `npm install` needed)

## Quick Start

Linux / macOS:

```bash
./run.sh test
```

Windows PowerShell:

```powershell
.\run.ps1 test
```

Direct Node.js:

```bash
node run.mjs test
```

Cleanup:

```bash
./run.sh down
```

## Folder Structure

- `Dockerfile`, `docker-compose.yml`: SQL Server 2022 container with mounted `src/` and `tests/`.
- `run.mjs`, `run.sh`, `run.ps1`: cross-platform runner (`up`, `run`, `test`, `down`).
- `src/01-bootstrap.sql`: creates the `SfhInitiator` and `SfhTarget` databases.
- `src/02-setup.sql`: enables Service Broker, creates equivalent contracts and services, and adds local routes.
- `src/03-demo-dialog.sql`: sends an XML request, receives a correlated XML response, and records the result.
- `src/09-cleanup.sql`: removes local routes and drops both lab databases.
- `tests/01-verify.sql`: verifies the correlation key and response value.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
