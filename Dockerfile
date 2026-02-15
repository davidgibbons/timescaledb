ARG CRUNCHY_POSTGRES_VERSION=ubi9-18.1-2550
ARG PG_MAJOR=18
ARG POSTGRES_SOURCE_VERSION=18.1
ARG TIMESCALEDB_VERSION=2.23.0

FROM registry.developers.crunchydata.com/crunchydata/crunchy-postgres:${CRUNCHY_POSTGRES_VERSION} AS builder

ARG PG_MAJOR
ARG POSTGRES_SOURCE_VERSION
ARG TIMESCALEDB_VERSION

USER root

RUN microdnf install -y \
      ca-certificates \
      gcc \
      gcc-c++ \
      git \
      make \
      cmake \
      perl \
      tar \
      xz \
      m4 \
      gettext \
      diffutils \
      findutils \
      openssl-devel \
      zlib-devel \
      libicu-devel \
      llvm-devel \
      clang && \
    microdnf clean all

WORKDIR /tmp/toolchain

RUN curl -fsSL "https://ftp.gnu.org/gnu/bison/bison-3.8.2.tar.xz" -o bison.tar.xz && \
    tar -xf bison.tar.xz && \
    cd bison-3.8.2 && \
    ./configure --prefix=/usr/local && \
    make -j"$(nproc)" && \
    make install

RUN curl -fsSL "https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz" -o flex.tar.gz && \
    tar -xzf flex.tar.gz && \
    cd flex-2.6.4 && \
    ./configure --prefix=/usr/local && \
    make -j"$(nproc)" && \
    make install

WORKDIR /tmp/postgres-src

RUN curl -fsSL "https://ftp.postgresql.org/pub/source/v${POSTGRES_SOURCE_VERSION}/postgresql-${POSTGRES_SOURCE_VERSION}.tar.gz" -o postgresql.tar.gz && \
    tar -xzf postgresql.tar.gz && \
    mv "postgresql-${POSTGRES_SOURCE_VERSION}" source

WORKDIR /tmp/postgres-src/source

RUN ./configure --prefix=/usr/pgsql-${PG_MAJOR} --with-openssl --without-readline --without-zlib && \
    make -j"$(nproc)" && \
    make install

WORKDIR /tmp/timescaledb-src

RUN curl -fsSL "https://github.com/timescale/timescaledb/archive/refs/tags/${TIMESCALEDB_VERSION}.tar.gz" -o timescaledb.tar.gz && \
    tar -xzf timescaledb.tar.gz && \
    mv "timescaledb-${TIMESCALEDB_VERSION}" source

WORKDIR /tmp/timescaledb-src/source

RUN ./bootstrap -DPG_CONFIG=/usr/pgsql-${PG_MAJOR}/bin/pg_config -DREGRESS_CHECKS=OFF -DWARNINGS_AS_ERRORS=OFF && \
    cd build && \
    make -j"$(nproc)" && \
    make install DESTDIR=/tmp/timescaledb-install

FROM registry.developers.crunchydata.com/crunchydata/crunchy-postgres:${CRUNCHY_POSTGRES_VERSION}

ARG PG_MAJOR

USER root

# Remove packaged TimescaleDB if present before overlaying custom-built artifacts.
RUN microdnf remove -y "timescaledb_${PG_MAJOR}" || true

COPY --from=builder /tmp/timescaledb-install/usr/pgsql-${PG_MAJOR}/lib/timescaledb*.so /usr/pgsql-${PG_MAJOR}/lib/
COPY --from=builder /tmp/timescaledb-install/usr/pgsql-${PG_MAJOR}/share/extension/timescaledb* /usr/pgsql-${PG_MAJOR}/share/extension/

RUN microdnf clean all

USER 26
