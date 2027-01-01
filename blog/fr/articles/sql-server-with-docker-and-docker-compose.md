# Exécuter SQL Server avec Docker et Docker Compose

> Créez un environnement local reproductible SQL Server 2022 avec Docker Compose, des scripts multiplateformes, des tests automatisés et des preuves réelles.

- Author: Paulo R. Pereira Jr.
- Language: fr
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: Docker, Docker Compose, SQL Server, T-SQL

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose

## Problème

Tester du T-SQL sur un serveur de développement partagé ou sur une installation locale ancienne introduit un état caché. Des tables oubliées, des options de base modifiées et des différences d'outillage entre Windows et Linux rendent toute expérience difficile à reproduire.

L'objectif est de fournir un environnement autonome SQL Server 2022 Developer Edition via Docker Compose qui démarre proprement, attend le healthcheck SQL réel, exécute la préparation et les assertions dans le conteneur, enregistre les sorties dans `/output` et nettoie tout à la fin.

## Solution et Architecture

Docker constitue la frontière d'exécution portable. L'image `mcr.microsoft.com/mssql/server:2022-latest` embarque déjà `/opt/mssql-tools18/bin/sqlcmd`, évitant toute installation SQL sur l'hôte. Un script Node.js unique (`run.mjs`) gère le cycle complet tandis que `run.sh` et `run.ps1` relaient simplement les arguments.

```mermaid
flowchart LR
  Host[Runner: run.mjs / .sh / .ps1] --> Compose[Docker Compose up --wait]
  Compose --> Sql[(Conteneur SQL Server 2022)]
  Sql --> Setup[src/01..03 Étapes SQL]
  Setup --> Verify[tests/01-verify.sql]
  Verify --> Output[output/demo.txt + tests.txt]
  Output --> Cleanup[src/09-cleanup.sql + down -v]
```

Le blog reste totalement indépendant des fichiers exécutables : vous pouvez récupérer uniquement le dossier [`blog/labs/sql-server-with-docker-and-docker-compose`](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose) et exécuter tous les tests sans `npm install`.

z le scénario complet depuis le dossier du laboratoire :

```bash
# Linux / macOS
./run.sh test

# Windows PowerShell
.\run.ps1 test

# Node.js direct
node run.mjs test
```

## Cas d'Usage, Compromis et Limites

- **Cas d'usage** : développement local T-SQL, répétition de migrations, reproduction d'anomalies de plans ou de verrous et pipelines CI.
- **Hors périmètre** : production ou benchmarks dépendants d'un stockage SAN matériel.
- **Sécurité** : le mot de passe par défaut du laboratoire et `sqlcmd -C` ne conviennent qu'aux conteneurs jetables locaux. En production, imposez la validation TLS et des comptes à moindre privilège.
- **Mémoire et ports** : SQL Server sous Linux exige au moins 2 Go de RAM ; définissez `SQLSERVER_PORT=14331` si le port `1433` est déjà utilisé.
- **Différences Azure SQL** : Azure SQL Database restreint les instructions `USE` inter-bases et plusieurs paramètres au niveau serveur.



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
## Conclusion et Références

Traitez vos instances locales SQL Server comme une infrastructure jetable. Réunir préparation, démonstration, assertions et nettoyage dans un dossier Docker Compose autonome transforme des extraits fragiles en preuves reproductibles.

- [Microsoft Learn: Quickstart: Run SQL Server Linux container images with Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker)
- [Microsoft Learn: Configure and customize SQL Server Docker containers](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-docker-container-configure)
- [Docker Docs: Compose file healthcheck reference](https://docs.docker.com/reference/compose-file/services/#healthcheck)
