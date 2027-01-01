# Lab: Generating XML with FOR XML in SQL Server

![FOR XML output shapes](./images/001-generating-xml-with-for-xml.svg)

Self-contained SQL Server 2022 lab demonstrating `FOR XML RAW`, `AUTO`, `PATH`, `EXPLICIT`, `ELEMENTS ABSENT`, `ELEMENTS XSINIL`, and `BINARY BASE64` with automated assertions.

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
- `src/02-setup.sql`: creates deterministic category and product tables with NULL and `varbinary` values.
- `src/03-demo-modes.sql`: executes RAW, AUTO, PATH, EXPLICIT, XSINIL, and BINARY BASE64 examples.
- `src/09-cleanup.sql`: removes demo tables in foreign-key-safe order.
- `tests/01-verify.sql`: asserts XML structure, null semantics, and Base64 binary encoding.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
