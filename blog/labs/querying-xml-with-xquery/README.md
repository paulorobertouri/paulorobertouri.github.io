# Lab: Querying and Modifying XML with XQuery in SQL Server

![XQuery read and modify paths](./images/001-querying-xml-with-xquery-in-sql-server.svg)

Self-contained SQL Server 2022 lab demonstrating XQuery `.query()`, `.value()`, `.exist()`, `.nodes()`, `.modify()` (replace, insert, delete), and `WITH XMLNAMESPACES`.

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
- `src/01-bootstrap.sql`: creates `SqlFromHellLab`.
- `src/02-setup.sql`: creates and seeds `dbo.XQueryDocumentProbe`.
- `src/03-demo-querying-xml-with-xquery.sql`: demonstrates reading, shredding, atomic modifications, and XML namespaces.
- `src/09-cleanup.sql`: drops lab objects cleanly.
- `tests/01-verify.sql`: asserts read methods, XML DML mutations, and namespace resolution.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
