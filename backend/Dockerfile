FROM rust:1.86-slim-bookworm AS builder
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends pkg-config libssl-dev && rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock* ./
COPY migrations ./migrations
COPY data ./data
COPY src ./src

RUN cargo build --release

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=builder /app/target/release/orixo-backend /usr/local/bin/orixo-backend
COPY --from=builder /app/migrations /app/migrations

ENV BIND_ADDR=0.0.0.0:8080
EXPOSE 8080
CMD ["orixo-backend"]
