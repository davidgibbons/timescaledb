# TimescaleDB Image for Crunchy PGO

Custom TimescaleDB image built from Crunchy Data's `crunchy-postgres` image for use with PGO.

## Compatibility Baseline

This repo tracks the Crunchy PGO components reference (latest as of 2026-02-15, PGO `6.0.0`) and is currently configured for PostgreSQL `18.1`.

- Base image tag: `registry.developers.crunchydata.com/crunchydata/crunchy-postgres:ubi9-18.1-2550`

Source: [Crunchy Postgres Operator Components](https://access.crunchydata.com/documentation/postgres-operator/latest/references/components)

## What Gets Installed

The Dockerfile validates that the PG18 Timescale package exists (or installs it if missing):

- `timescaledb_18`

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
