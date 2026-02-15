ARG CRUNCHY_POSTGRES_VERSION=ubi9-18.1-2550
FROM registry.developers.crunchydata.com/crunchydata/crunchy-postgres:${CRUNCHY_POSTGRES_VERSION}

ARG PG_MAJOR=18

USER root

RUN (rpm -q "timescaledb_${PG_MAJOR}" || microdnf install -y "timescaledb_${PG_MAJOR}") && \
    microdnf clean all

USER 26
