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



## Inicia el Contenedor

Compose crea la imagen y espera el healthcheck real de SQL Server:

```bash
docker compose up -d --build --wait
```

## Comprueba el Motor

```sql
SELECT @@VERSION AS SqlServerVersion;
SELECT DB_NAME() AS DatabaseName;
```

```text
Microsoft SQL Server 2022
SqlFromHellLab
```

## Ejecuta Configuración y Demo

```bash
node run.mjs run
```

Los scripts crean datos deterministas e imprimen la salida real. El setup completo está en `src/02-setup.sql`.

## Ejecuta las Aserciones

```bash
node run.mjs test
```

```text
PASS: SQL Server 2022 está accesible.
PASS: la base SqlFromHellLab fue creada.
PASS: las filas demostradas son válidas.
```

## Elimina Todo

```bash
./run.sh down
```

Este comando elimina el contenedor y el volumen descartable. Los scripts completos están en el [laboratorio Docker](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose).

## Artículos Relacionados

- [Monólogo de Service Broker](/es/articles/service-broker-monologue-in-docker/)
- [Activación de Cola de Service Broker](/es/articles/service-broker-queue-activation/)

## Conclusión y Referencias

Trata las instancias locales de SQL Server como infraestructura desechable. Empaquetar configuración, demostración, pruebas y limpieza en una carpeta Docker Compose independiente convierte ejemplos de blog en evidencia verificable.

- [Microsoft Learn: Quickstart: Run SQL Server Linux container images with Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker)
- [Microsoft Learn: Configure and customize SQL Server Docker containers](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-docker-container-configure)
- [Docker Docs: Compose file healthcheck reference](https://docs.docker.com/reference/compose-file/services/#healthcheck)
