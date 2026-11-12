FROM python:3.15-alpine3.24

ENV UV_PROJECT_ENVIRONMENT=/usr/local
ENV UV_PYTHON_DOWNLOADS=0

RUN --mount=from=ghcr.io/astral-sh/uv:0.13,source=/uv,target=/bin/uv \
    --mount=type=cache,target=/root/.cache/uv                        \
    --mount=type=bind,source=pyproject.toml,target=pyproject.toml    \
    --mount=type=bind,source=uv.lock,target=uv.lock                  \
    uv sync                                                          \
        --frozen                                                     \
        --no-dev                                                     \
        --no-install-project                                         \
        --link-mode=copy                                             \
        --compile-bytecode

RUN addgroup -S app && adduser -S app -G app

USER app

WORKDIR /app

COPY --chown=app:app app ./app

CMD ["python", "-O", "-m", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
