# Redis (local Docker image)

Minimalist redis build

## Description

This repository contains a Dockerfile for building a Redis image and a sample configuration file.

Files of interest:

- [Dockerfile](Dockerfile)
- [redis.conf](redis.conf)

## Prerequisites

- Docker installed (docker CLI).

## Quickstart

1. Build the image:

```
docker build -t redis-local .
```

2. Run the container (bind port 6379 and use the provided `redis.conf`):

```
docker run -d --name redis-local -p 6379:6379 \
  -v "$PWD/redis.conf:/usr/local/etc/redis/redis.conf:ro" \
  redis-local redis-server /usr/local/etc/redis/redis.conf
```

Replace `-v` mapping with an absolute path on your host if needed.

3. Test with `redis-cli` (on host or inside container):

```
docker run --rm -it --network host redis-local redis-cli -h 127.0.0.1 -p 6379 ping
```

Or, if `redis-cli` is installed locally:

```
redis-cli -h 127.0.0.1 -p 6379 ping
```

## Configuration

The repository includes a sample configuration file at [redis.conf](redis.conf). Edit or mount your own config as needed.

## Contributing

Contributions are welcome. Open an issue or submit a PR with changes. Keep changes minimal and focused.

## License

No license file is included in this repository. Check with the repository owner for licensing details before redistributing.
