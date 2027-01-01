# Lab: Service Broker Monologue, Dialogs, Activation, and XML Messages

![Service Broker dialog flow](./images/001-service-broker-monologue-in-docker-dialog-lab.svg)

Self-contained SQL Server 2022 lab demonstrating `ENABLE_BROKER`, XML-validated message types, contracts, queues, internal activation procedures, conversation closure, and cleanup.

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
- `src/02-setup.sql`: enables Service Broker and creates the message type, contract, queue, service, and activation procedure.
- `src/03-demo-dialog.sql`: opens a dialog, sends two XML requests, waits for internal activation, and inspects results.
- `src/09-cleanup.sql`: disables activation and drops all Service Broker objects in dependency order.
- `tests/01-verify.sql`: verifies both XML messages were processed and the queue is drained.
- `output/`: real captured evidence (`demo.txt`, `tests.txt`, `run.log`, `summary.json`).
