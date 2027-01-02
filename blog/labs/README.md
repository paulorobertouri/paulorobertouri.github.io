# SQL From Hell Runnable Labs

Each directory under `labs/` is a **self-contained, reproducible Docker lab** published alongside the blog at `paulorobertouri.github.io/blog/labs/<lab>/`.

You can clone or copy any single lab folder on Linux, macOS, or Windows and run it with Docker and Node.js (zero npm dependencies required).

## Available Labs

| Lab                                                                                         | Description                                                             | Linux / macOS   | Windows PowerShell | Direct Node         |
| ------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- | --------------- | ------------------ | ------------------- |
| [`sql-server-with-docker-and-docker-compose`](./sql-server-with-docker-and-docker-compose/) | SQL Server 2022 container lifecycle with Docker Compose                 | `./run.sh test` | `.\run.ps1 test`   | `node run.mjs test` |
| [`generating-xml-with-for-xml`](./generating-xml-with-for-xml/)                             | Generating XML with RAW, AUTO, PATH, EXPLICIT, nulls, and binary Base64 | `./run.sh test` | `.\run.ps1 test`   | `node run.mjs test` |
| [`querying-xml-with-xquery`](./querying-xml-with-xquery/)                                   | Reading, shredding, modifying, and querying namespaced XML with XQuery  | `./run.sh test` | `.\run.ps1 test`   | `node run.mjs test` |
| [`xml-columns-and-primary-xml-indexes`](./xml-columns-and-primary-xml-indexes/)             | Storing XML columns with primary and secondary XML indexes              | `./run.sh test` | `.\run.ps1 test`   | `node run.mjs test` |
| [`service-broker-monologue-in-docker`](./service-broker-monologue-in-docker/)               | Asynchronous Service Broker queues, contracts, dialogs, and activation  | `./run.sh test` | `.\run.ps1 test`   | `node run.mjs test` |     | [`service-broker-cross-database-dialog`](./service-broker-cross-database-dialog/) | Cross-database XML request and response conversation | `./run.sh test` | `\.\run.ps1 test` | `node run.mjs test` |
| [`service-broker-queue-activation`](./service-broker-queue-activation/)                     | Asynchronous queue activation procedure and result recording            | `./run.sh test` | `\.\run.ps1 test`  | `node run.mjs test` |

## Standard Layout

Every lab follows the same predictable layout:

```text
<lab>/
├── Dockerfile
├── docker-compose.yml
├── README.md
├── run.mjs
├── run.sh
├── run.ps1
├── images/
├── src/
├── tests/
└── output/
```

## Actions

- `up`: Build and start the container, waiting for the SQL Server healthcheck.
- `run`: Start the container, execute `src/` setup and demo scripts, and capture `output/demo.txt`.
- `test`: Start the container, execute `src/` setup and demos, run `tests/` assertions, run `src/09-cleanup.sql`, and record `output/demo.txt`, `output/tests.txt`, `output/run.log`, and `output/summary.json`.
- `down`: Stop the container and remove its disposable Docker volume.
