# Ejecutar SQL Server con Docker y Docker Compose

> Crea un entorno local reproducible de SQL Server 2022 con Docker Compose, scripts multiplataforma, pruebas automatizadas y evidencia real de salida.

- Author: Paulo R. Pereira Jr.
- Language: es
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: Docker, Docker Compose, SQL Server, T-SQL

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose

## Problema

Probar T-SQL en un servidor compartido de desarrollo o en una instalación local antigua introduce estado oculto. Tablas olvidadas, opciones de base de datos modificadas y diferencias de herramientas entre Windows y Linux hacen que un experimento sea difícil de repetir con precisión.

El objetivo es construir un entorno independiente de SQL Server 2022 Developer Edition con Docker Compose que arranque de forma predecible, espere al healthcheck real, ejecute configuración y pruebas dentro del contenedor, capture las salidas en `/output` y elimine todo al finalizar.

## Solución y Arquitectura

Docker define el límite portátil de ejecución. La imagen `mcr.microsoft.com/mssql/server:2022-latest` ya incluye `/opt/mssql-tools18/bin/sqlcmd`, por lo que no se requieren clientes SQL en el host. Un único script Node.js (`run.mjs`) gestiona el ciclo completo y `run.sh` / `run.ps1` actúan solo como envoltorios delgados.

```mermaid
flowchart LR
  Host[Runner: run.mjs / .sh / .ps1] --> Compose[Docker Compose up --wait]
  Compose --> Sql[(Contenedor SQL Server 2022)]
  Sql --> Setup[src/01..03 Etapas SQL]
  Setup --> Verify[tests/01-verify.sql]
  Verify --> Output[output/demo.txt + tests.txt]
  Output --> Cleanup[src/09-cleanup.sql + down -v]
```

Esta separación mantiene el blog independiente de los archivos ejecutables: puedes descargar solo la carpeta [`blog/labs/sql-server-with-docker-and-docker-compose`](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose) y ejecutar las pruebas sin instalar dependencias de npm.

## Casos de Uso, Compensaciones y Limitaciones

- **Casos de uso**: desarrollo local en T-SQL, ensayos de migración, reproducción de bloqueos o planes de ejecución y pipelines de CI.
- **No recomendado para**: cargas de producción o pruebas de rendimiento dependientes de almacenamiento SAN dedicado.
- **Límite de seguridad**: la contraseña por defecto del laboratorio y `sqlcmd -C` son válidos únicamente en contenedores locales desechables. En producción exige validación TLS y credenciales gestionadas.
- **Memoria y puertos**: SQL Server en Linux requiere al menos 2 GB de RAM; si el puerto `1433` está ocupado, define `SQLSERVER_PORT=14331`.
- **Diferencias con Azure SQL**: Azure SQL Database restringe `USE` entre bases de datos y opciones a nivel de servidor.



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
## Conclusión y Referencias

Trata las instancias locales de SQL Server como infraestructura desechable. Empaquetar configuración, demostración, pruebas y limpieza en una carpeta Docker Compose independiente convierte ejemplos de blog en evidencia verificable.

- [Microsoft Learn: Quickstart: Run SQL Server Linux container images with Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker)
- [Microsoft Learn: Configure and customize SQL Server Docker containers](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-docker-container-configure)
- [Docker Docs: Compose file healthcheck reference](https://docs.docker.com/reference/compose-file/services/#healthcheck)
