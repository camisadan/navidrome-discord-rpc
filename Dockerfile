FROM rust:1.88-bookworm AS builder

WORKDIR /app

COPY Cargo.toml Cargo.lock ./
COPY src ./src

RUN cargo build --locked --release

FROM debian:bookworm-slim AS runtime

RUN useradd --system --uid 10001 --create-home app \
    && apt-get update \
    && apt-get install --yes --no-install-recommends ca-certificates libssl3 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/target/release/navidrome-discord-rpc /usr/local/bin/navidrome-discord-rpc

USER app

ENTRYPOINT ["/usr/local/bin/navidrome-discord-rpc"]
