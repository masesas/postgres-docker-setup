FROM postgres:16

RUN apt-get update && \
    apt-get install -y postgis postgresql-16-postgis-3 && \
    rm -rf /var/lib/apt/lists/*

COPY ./init/ /docker-entrypoint-initdb.d/
#COPY ./migrations/ /migrations/

RUN chmod -R +x /docker-entrypoint-initdb.d
