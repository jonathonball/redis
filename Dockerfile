# Stage 1: Build Stage
FROM alpine:3.19 AS builder

# Define Redis version
ARG REDIS_VERSION=8.4.0

# Install build dependencies
RUN apk add --no-cache \
    curl \
    make \
    gcc \
    g++ \
    musl-dev \
    linux-headers \
    tcl-dev \
    openssl-dev \
    libstdc++ \
    libstdc++-dev \
    musl-dev

# Download and extract Redis source
RUN curl -fL http://download.redis.io/releases/redis-${REDIS_VERSION}.tar.gz -o redis.tar.gz && \
    mkdir -p /usr/src/redis && \
    tar -xzf redis.tar.gz -C /usr/src/redis --strip-components=1 && \
    rm redis.tar.gz

# Compile Redis
# We use MALLOC=libc because jemalloc (default) can be tricky on musl/alpine
RUN make -C /usr/src/redis -j$(nproc) MALLOC=libc LDFLAGS="-static-libstdc++"

# Stage 2: Final Runtime Stage
FROM alpine:3.19

# Create redis user and group
RUN addgroup -S redis && adduser -S redis -G redis
RUN mkdir /etc/redis && chown redis:redis /etc/redis

# Install runtime dependencies (libcrypto/ssl if needed)
RUN apk add --no-cache libcrypto3 libssl3 libstdc++

# Copy binaries from the builder stage
COPY --from=builder /usr/src/redis/src/redis-server /usr/local/bin/
COPY --from=builder /usr/src/redis/src/redis-cli /usr/local/bin/

# Create data directory with correct permissions
RUN mkdir /data && chown redis:redis /data
VOLUME /data
WORKDIR /data

# Expose default Redis port
EXPOSE 6379

USER redis
CMD ["redis-server"]