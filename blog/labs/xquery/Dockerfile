FROM mcr.microsoft.com/mssql/server:2022-latest

USER root
COPY src /opt/sqlfromhell-lab/src
COPY tests /opt/sqlfromhell-lab/tests
RUN chmod -R a+rX /opt/sqlfromhell-lab
USER mssql
