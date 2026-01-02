# Builder stage
FROM golang:1.23-alpine AS builder

# Install git for fetching dependencies
RUN apk add --no-cache git

WORKDIR /build

# Copy go mod files first for better caching
COPY go.mod go.sum ./
RUN go mod download

# Copy source code
COPY . .

# Build the application with optimizations
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build \
    -ldflags="-s -w -X main.Version=docker" \
    -o server .

# =============================================================================
# Runtime stage
# =============================================================================
FROM alpine:3.19

# Install runtime dependencies
# - ca-certificates: for HTTPS connections
# - curl: for healthcheck
# - tzdata: for timezone support
RUN apk add --no-cache ca-certificates curl tzdata

# Install golang-migrate for database migrations
ARG MIGRATE_VERSION=v4.17.0
RUN curl -L https://github.com/golang-migrate/migrate/releases/download/${MIGRATE_VERSION}/migrate.linux-amd64.tar.gz | tar xvz \
    && mv migrate /usr/local/bin/migrate \
    && chmod +x /usr/local/bin/migrate

# Create non-root user for security
RUN addgroup -g 1000 appgroup \
    && adduser -u 1000 -G appgroup -D -h /app appuser

WORKDIR /app

# Copy binary from builder
COPY --from=builder /build/server .

# Copy migrations
COPY --from=builder /build/migrations ./migrations

# Change ownership
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Expose application port
EXPOSE 8080

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:8080/health || exit 1

# Run the application
CMD ["./server"]
