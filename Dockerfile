FROM python:3.12-alpine

# Bring in the uv binary (same tool you use locally)
COPY --from=ghcr.io/astral-sh/uv:0.13 /uv /bin/uv

WORKDIR /code

# Use the image's Python and don't download another one; copy files instead of hardlinking
ENV UV_PYTHON_DOWNLOADS=0 \
    UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1

# Install dependencies first (cached layer: only rebuilt when the lockfile changes)
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-install-project

# Then copy the code and install your package itself
COPY . .
RUN uv sync --locked --no-dev

ENV PATH="/code/.venv/bin:$PATH" \
    FLASK_APP=docker_compose_tests.app \
    FLASK_RUN_HOST=0.0.0.0

EXPOSE 5000
CMD ["flask", "run"]