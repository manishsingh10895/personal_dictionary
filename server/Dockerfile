# Build stage
FROM rust:1.84 as builder

WORKDIR /app

# Copy manifests
COPY Cargo.toml Cargo.lock ./

# Copy source tree
COPY src ./src

# Build for release
RUN cargo build --release

# Runtime stage
FROM debian:bookworm-slim

# Install runtime dependencies
RUN apt-get update && apt-get install -y \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy the binary from builder
COPY --from=builder /app/target/release/adicty_sync_server /app/
# Copy any config files if needed
COPY config ./config

# Create a directory for the database
RUN mkdir -p /app/data

# Expose port
EXPOSE 8787

# Set environment variables
ENV HOST=0.0.0.0
ENV PORT=8787
ENV DATABASE_URL=/app/data/adicty.db
ENV RUST_LOG=adicty_sync_server=info,tower_http=info

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8787/v1/health || exit 1

# Run the binary
CMD ["./adicty_sync_server"]
