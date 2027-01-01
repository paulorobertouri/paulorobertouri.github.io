# Lab: XML Columns, Primary XML Indexes, and Secondary XML Indexes

![XML storage options](./images/001-xml-columns-and-primary-xml-indexes-in-sql-server.svg)

Self-contained SQL Server 2022 lab demonstrating hybrid relational + `xml` storage, primary XML index creation, secondary `PROPERTY` and `PATH` XML indexes, and catalog verification.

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
- `src/02-setup.sql`: creates `dbo.XmlDocumentProbe`, seeds XML orders, and builds primary + secondary XML indexes.
- `src/03-demo-storage.sql`: reads scalar values, filters with `.exist()`, shreds with `.nodes()`, and inspects `sys.xml_indexes`.
- `src/09-cleanup.sql`: drops the table and its XML indexes cleanly.
- `tests/01-verify.sql`: verifies document predicates and all three XML index definitions in `sys.xml_indexes`.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
