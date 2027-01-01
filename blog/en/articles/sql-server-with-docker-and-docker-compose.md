# Run SQL Server with Docker and Docker Compose

> Build a repeatable local SQL Server 2022 environment with Docker Compose, cross-platform runner scripts, automated assertions, and real captured output.

- Author: Paulo R. Pereira Jr.
- Language: en
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: Docker, Docker Compose, SQL Server, T-SQL

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose

## Problem

Testing T-SQL behavior on a shared development server or a long-lived local installation creates hidden state. Forgotten tables, lingering database options, mismatched collations, and missing host tools (`sqlcmd` versions, ODBC drivers, OS differences between Windows and Ubuntu) make experiments difficult to reproduce and even harder for another engineer to verify.

The bounded goal here is a single, self-contained Docker Compose environment running SQL Server 2022 Developer Edition that starts cleanly, waits until the engine accepts queries, runs setup and verification scripts inside the container, records real output evidence, and removes every artifact on teardown.

## Solution and Architecture

Docker becomes the portable execution boundary. Instead of requiring readers to install SQL Server or `sqlcmd` locally on Ubuntu, macOS, or Windows, the container image (`mcr.microsoft.com/mssql/server:2022-latest`) already bundles `/opt/mssql-tools18/bin/sqlcmd`. A single Node.js script (`run.mjs`) owns the lifecycle, while `run.sh` and `run.ps1` act as thin wrappers.

```mermaid
flowchart LR
  Host[Runner: run.mjs / .sh / .ps1] --> Compose[Docker Compose up --wait]
  Compose --> Sql[(SQL Server 2022 Container)]
  Sql --> Setup[src/01..03 SQL Stages]
  Setup --> Verify[tests/01-verify.sql]
  Verify --> Output[output/demo.txt + tests.txt]
  Output --> Cleanup[src/09-cleanup.sql + down -v]
```

This separation keeps the blog publication completely independent from the runnable lab files: you can download or clone only the [`blog/labs/sql-server-with-docker-and-docker-compose`](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose) folder and execute the entire suite without installing any npm packages.

## Use Cases, Tradeoffs, and Failure Modes

- **Best fit**: local T-SQL development, migration dry runs, reproducing query-plan or locking bugs, and CI verification pipelines.
- **Non-use cases**: production workloads, shared multi-team staging databases, or benchmarks that depend on enterprise SAN storage I/O.
- **Security boundary**: default local passwords (`SqlFromHell_Local_2026!`) and `sqlcmd -C` are acceptable only inside disposable local containers. Production connections must enforce TLS certificate validation, least-privilege logins, and secret managers.
- **Port collisions and memory limits**: SQL Server on Linux requires at least 2 GB of container RAM. If another instance already listens on `1433`, set `SQLSERVER_PORT=14331`.
- **Platform differences**: Azure SQL Database does not support cross-database `USE` statements or server-scoped settings the same way as SQL Server in Docker; test Azure-specific constraints against Azure SQL Edge or an Azure SQL staging instance when targeting PaaS.



## Verified Lab Example

This minimal stage shows the central behavior. The lab also contains setup, cleanup, and the full reproducible scenario.

> File: [`src/03-demo-environment.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/sql-server-with-docker-and-docker-compose/src/03-demo-environment.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

SELECT
    CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(30)) AS ProductVersion,
    CAST(SERVERPROPERTY('Edition') AS nvarchar(50)) AS Edition,
    DB_NAME() AS CurrentDatabase;

SELECT
    ProbeId,
    ProbeName
FROM dbo.DockerProbe
ORDER BY ProbeId;
GO
```

> File: [`tests/01-verify.sql`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/sql-server-with-docker-and-docker-compose/tests/01-verify.sql)

```sql
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
USE SqlFromHellLab;
GO

DECLARE @ProbeCount int = (SELECT COUNT(*) FROM dbo.DockerProbe);

IF @ProbeCount <> 2
    THROW 50001, 'FAIL: Expected 2 rows in dbo.DockerProbe.', 1;

IF NOT EXISTS
(
    SELECT 1
    FROM dbo.DockerProbe
    WHERE ProbeName = N'Docker SQL Server container is healthy'
)
    THROW 50002, 'FAIL: Missing expected health probe row.', 1;

PRINT 'PASS: SQL Server 2022 container connectivity verified.';
PRINT 'PASS: Deterministic schema and 2 probe rows verified.';
GO
```

## Captured Result

> File: [`output/demo.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/sql-server-with-docker-and-docker-compose/output/demo.txt)

```text
=== src/02-setup.sql ===
Changed database context to 'SqlFromHellLab'.
Setup complete: dbo.DockerProbe created with 2 deterministic rows.

=== src/03-demo-environment.sql ===
Changed database context to 'SqlFromHellLab'.
ProductVersion Edition CurrentDatabase
-------------- ------- ---------------
16.0.4335.5 Developer Edition (64-bit) SqlFromHellLab
ProbeId ProbeName
------- ---------
1 Docker SQL Server container is healthy
2 Schema and seed data are reproducible
```

> File: [`output/tests.txt`](https://github.com/paulorobertouri/paulorobertouri.github.io/blob/main/blog/labs/sql-server-with-docker-and-docker-compose/output/tests.txt)

```text
=== tests/01-verify.sql ===
Changed database context to 'SqlFromHellLab'.
PASS: SQL Server 2022 container connectivity verified.
PASS: Deterministic schema and 2 probe rows verified.
```
## Conclusion and References

Treat local SQL Server instances as disposable infrastructure. Encoding setup, demonstration, assertions, and cleanup into a self-contained Docker Compose folder turns fragile blog snippets into repeatable engineering evidence.

- [Microsoft Learn: Quickstart: Run SQL Server Linux container images with Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker)
- [Microsoft Learn: Configure and customize SQL Server Docker containers](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-docker-container-configure)
- [Docker Docs: Compose file healthcheck reference](https://docs.docker.com/reference/compose-file/services/#healthcheck)
