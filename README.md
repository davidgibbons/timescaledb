# TimescaleDB Image for Crunchy PGO

Custom TimescaleDB image built from Crunchy Data's `crunchy-postgres` image for use with PGO.

## Compatibility Baseline

This repo tracks the Crunchy PGO components reference (latest as of 2026-02-15, PGO `6.0.0`) and is currently configured for PostgreSQL `18.1`.

- Base image tag: `registry.developers.crunchydata.com/crunchydata/crunchy-postgres:ubi9-18.1-2550`

Source: [Crunchy Postgres Operator Components](https://access.crunchydata.com/documentation/postgres-operator/latest/references/components)

## What Gets Installed

The Dockerfile uses a two-stage build:

1. Builder stage (from the same Crunchy base image) compiles:
- PostgreSQL `18.1` headers/toolchain for extension compilation
- TimescaleDB `2.23.0` from source (includes TSL)

2. Runtime stage (Crunchy `ubi9-18.1-2550`) copies extension artifacts into:
- `/usr/pgsql-18/lib` (includes `timescaledb-tsl-2.23.0.so`)
- `/usr/pgsql-18/share/extension`

The runtime image remains compatible with Crunchy PGO while providing the full TimescaleDB extension set, including TSL libraries.

## GitHub Action Build and Push

Workflow: `.github/workflows/build-and-push.yml`

On push to `main`/`master` (or manual dispatch), it builds and pushes to:

- `ghcr.io/davidgibbons/timescaledb:pg18`
- `ghcr.io/davidgibbons/timescaledb:pg18.1`
- `ghcr.io/davidgibbons/timescaledb:pg18.1-pgo6`

## Using in a PostgresCluster

Set your image in the `PostgresCluster` spec, for example:

```yaml
spec:
  image: ghcr.io/davidgibbons/timescaledb:pg18.1-pgo6
```
