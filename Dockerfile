FROM rust:bookworm@sha256:e8e9a26557403bec5a37ba8b0c3f57ec0992f984ade7dee820071ab418a86b85 AS build
WORKDIR /src
COPY Cargo.toml Cargo.lock ./
COPY src src
COPY _prompts _prompts
RUN cargo build --release --locked

FROM debian:bookworm-slim@sha256:8fc23199a66929a35c183c2592c022cd5a99f07fd512fc0e1b9cee4b7329fe2c
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libssl3 poppler-utils tesseract-ocr && rm -rf /var/lib/apt/lists/* && useradd --create-home operations
COPY --from=build /src/target/release/operations-assistant /usr/local/bin/operations-assistant
USER operations
WORKDIR /home/operations
ENV LISTEN=0.0.0.0:8080
EXPOSE 8080
ENTRYPOINT ["operations-assistant"]
CMD ["--help"]
