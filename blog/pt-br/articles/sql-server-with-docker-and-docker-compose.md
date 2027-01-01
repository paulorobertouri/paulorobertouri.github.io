# Como executar SQL Server com Docker e Docker Compose

> Crie um ambiente local reproduzível de SQL Server 2022 com Docker Compose, scripts multiplataforma, testes automatizados e evidências reais de saída.

- Author: Paulo R. Pereira Jr.
- Language: pt-BR
- Published: 2026-12-31
- Updated: 2027-01-01
- Category: Development
- Level: intermediate
- Tags: Docker, Docker Compose, SQL Server, T-SQL

> Runnable Docker Lab: https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose

## Problema

Testar T-SQL em um servidor compartilhado de desenvolvimento ou em uma instalação local antiga sempre esconde estado residual. Tabelas esquecidas, opções de banco alteradas em testes anteriores, collations diferentes e divergências entre Windows e Linux (versão do `sqlcmd`, drivers ODBC, permissões) transformam um experimento simples em algo difícil de repetir.

O objetivo aqui é direto: montar um laboratório independente de SQL Server 2022 Developer Edition via Docker Compose que sobe de forma determinística, aguarda o healthcheck real do banco, executa setup e asserções dentro do container, grava as saídas reais em `/output` e limpa tudo ao final.

## Solução e Arquitetura

O Docker funciona como fronteira portável de execução. Em vez de exigir instalação local do SQL Server ou do `sqlcmd` no host, usamos a imagem oficial `mcr.microsoft.com/mssql/server:2022-latest`, que já inclui `/opt/mssql-tools18/bin/sqlcmd`. Um único script Node.js (`run.mjs`) concentra toda a lógica do ciclo de vida, enquanto `run.sh` e `run.ps1` apenas encaminham argumentos.

```mermaid
flowchart LR
  Host[Runner: run.mjs / .sh / .ps1] --> Compose[Docker Compose up --wait]
  Compose --> Sql[(Container SQL Server 2022)]
  Sql --> Setup[src/01..03 Etapas SQL]
  Setup --> Verify[tests/01-verify.sql]
  Verify --> Output[output/demo.txt + tests.txt]
  Output --> Cleanup[src/09-cleanup.sql + down -v]
```

Essa separação mantém o blog totalmente independente dos arquivos executáveis: você pode copiar apenas a pasta [`blog/labs/sql-server-with-docker-and-docker-compose`](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose) e executar todos os testes localmente sem `npm install`.

## Casos de Uso, Tradeoffs e Limitações

- **Quando usar**: desenvolvimento local de T-SQL, validação de migrações, reprodução controlada de bugs de planos ou locks e testes em CI.
- **Quando não usar**: cargas de produção, ambientes compartilhados sem isolamento de rede ou benchmarks dependentes de I/O de storage corporativo.
- **Segurança**: senhas padrão de laboratório (`SqlFromHell_Local_2026!`) e a flag `-C` do `sqlcmd` servem exclusivamente para containers descartáveis. Em produção, valide certificados TLS, use logins de menor privilégio e cofres de segredos.
- **Memória e portas**: o SQL Server no Linux exige no mínimo 2 GB de RAM dedicada ao container. Em conflitos de porta local, ajuste `SQLSERVER_PORT`.
- **Diferenças no Azure SQL**: o Azure SQL Database restringe comandos `USE` entre bancos e várias configurações em nível de servidor. Se o destino final for PaaS, valide esses pontos específicos em um ambiente Azure SQL de homologação.



## Inicie o Container

O Compose cria a imagem e aguarda o healthcheck real do SQL Server:

```bash
docker compose up -d --build --wait
```

## Verifique o Motor

```sql
SELECT @@VERSION AS SqlServerVersion;
SELECT DB_NAME() AS DatabaseName;
```

```text
Microsoft SQL Server 2022
SqlFromHellLab
```

## Execute a Configuração e a Demo

```bash
node run.mjs run
```

Os scripts criam dados determinísticos e imprimem o resultado real. O setup completo fica em `src/02-setup.sql`.

## Execute as Asserções

```bash
node run.mjs test
```

```text
PASS: SQL Server 2022 está acessível.
PASS: o banco SqlFromHellLab foi criado.
PASS: as linhas demonstradas são válidas.
```

## Remova Tudo

```bash
./run.sh down
```

Esse comando remove o container e o volume descartável. Os scripts completos estão no [laboratório Docker](https://github.com/paulorobertouri/paulorobertouri.github.io/tree/main/blog/labs/sql-server-with-docker-and-docker-compose).

## Artigos Relacionados

- [Monólogo do Service Broker](/pt-br/articles/service-broker-monologue-in-docker/)
- [Ativação de Fila do Service Broker](/pt-br/articles/service-broker-queue-activation/)

## Conclusão e Referências

Trate instâncias locais do SQL Server como infraestrutura descartável. Versionar setup, demonstração, testes e limpeza em uma pasta Docker Compose autocontida transforma exemplos frágeis em evidência verificável por qualquer pessoa.

- [Microsoft Learn: Quickstart: Run SQL Server Linux container images with Docker](https://learn.microsoft.com/en-us/sql/linux/quickstart-install-connect-docker)
- [Microsoft Learn: Configure and customize SQL Server Docker containers](https://learn.microsoft.com/en-us/sql/linux/sql-server-linux-docker-container-configure)
- [Docker Docs: Compose file healthcheck reference](https://docs.docker.com/reference/compose-file/services/#healthcheck)
