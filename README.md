# docker-compose-tests

A small Flask web app that counts page visits in Redis and runs as two containers with Docker Compose.

This is the classic Docker Compose "hit counter" exercise, updated for a current toolchain: Python 3.12, [uv](https://docs.astral.sh/uv/) for dependency management, and the current Compose Specification.

## How it works

```
 browser ──► localhost:8000 ──► web (Flask, port 5000) ──► redis (port 6379)
```

- **web**: a Flask app built from the local `Dockerfile`. Each request to `/` increments a `hits` counter in Redis and returns the current count.
- **redis**: the official `redis:8-alpine` image, used as the counter store.

The app reaches Redis at the hostname `redis`, which is the Compose service name. Compose puts both containers on a shared network where service names resolve as hostnames. As a result, the app only works when run through Compose, not with `python app.py` on your machine.

If Redis isn't ready yet when a request arrives, the app retries the connection up to 5 times, 0.5 s apart, before failing.

## Project structure

```
.
├── Dockerfile               # Python 3.12 Alpine image, installs deps with uv
├── docker-compose.yml       # web + redis services
├── pyproject.toml           # project metadata and dependencies (flask, redis)
├── uv.lock                  # locked dependency versions
└── src/
    └── docker_compose_tests/
        ├── __init__.py
        └── app.py           # Flask app
```

## Requirements

- [Docker](https://docs.docker.com/get-docker/) with the Compose plugin (`docker compose`)
- [uv](https://docs.astral.sh/uv/getting-started/installation/), only for local development outside Docker

## Running the app

Build the image and start both services:

```bash
docker compose up --build
```

Open <http://localhost:8000>. You should see:

```
Hello Docker! I have been seen 1 times.
```

The count goes up each time you refresh.

`--build` rebuilds the `web` image so that code changes are included. If nothing has changed since the last build, `docker compose up` is enough.

## Stopping and cleaning up

| Command | What it does |
|---|---|
| `Ctrl+C` or `docker compose stop` | Stops the containers but keeps them |
| `docker compose down` | Stops and removes this project's containers and network |
| `docker compose down --rmi all` | Same as above, and also removes the `web-app` and `redis` images |

The hit counter is stored in the Redis container, without a volume, so it resets to 1 after `docker compose down`.

## Local development

Install the dependencies into a local virtual environment:

```bash
uv sync
```

The Dockerfile installs from `uv.lock` with `uv sync --locked`, so the container gets exactly the same package versions as your local environment. After changing dependencies (`uv add <package>`), commit the updated `uv.lock` and rebuild with `docker compose up --build`.

Check the Compose file for errors without starting anything:

```bash
docker compose config
```

## Changes from the original tutorial

| Original tutorial | This project |
|---|---|
| `python:3.7-alpine` (end of life) | `python:3.12-alpine` |
| `requirements.txt` + `pip install` | `pyproject.toml` + `uv.lock`, installed with `uv sync --locked` |
| `app.py` at the project root | Packaged under `src/docker_compose_tests/` (`FLASK_APP=docker_compose_tests.app`) |
| `version: "3.0"` in the Compose file | Removed (obsolete in current Compose) |
| `image: redis` | Pinned to `redis:8-alpine` |
| `cache.reset_retry_count()` | Removed (not a method in current redis-py) |
