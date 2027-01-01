# Lab: Run SQL Server with Docker and Docker Compose

![Docker SQL Server lab lifecycle](./images/001-sql-server-with-docker-and-docker-compose.svg)

Self-contained SQL Server 2022 Developer lab demonstrating a repeatable Docker Compose lifecycle: build, healthcheck, schema setup, verification, and cleanup.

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

Cleanup (stop container and delete disposable volume):

```bash
./run.sh down
```

## Configuration

- `MSSQL_SA_PASSWORD`: overrides the local-only lab password (`SqlFromHell_Local_2026!`). Never reuse lab credentials in shared or production environments.
- `SQLSERVER_PORT`: overrides the host port (default `1433`).

## Folder Structure

- `Dockerfile` and `docker-compose.yml`: SQL Server 2022 container with healthcheck and mounted lab scripts.
- `run.mjs`, `run.sh`, `run.ps1`: cross-platform runner supporting `up`, `run`, `test`, and `down`.
- `src/01-bootstrap.sql`: creates `SqlFromHellLab`.
- `src/02-setup.sql`: creates and seeds `dbo.DockerProbe`.
- `src/03-demo-environment.sql`: prints engine version, edition, and seeded probe rows.
- `src/09-cleanup.sql`: drops lab objects cleanly.
- `tests/01-verify.sql`: asserts row count and deterministic seed values.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
