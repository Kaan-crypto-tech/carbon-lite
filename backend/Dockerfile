# Base images are pinned by digest. Update the tag and digest together.
FROM ghcr.io/astral-sh/uv:0.13.15@sha256:9e1afff0fa28872489c48436636abdb8b81f1a7cb4ad2052e73cb28b834f0027 AS uv

FROM docker.io/library/python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7 AS build
COPY --from=uv /uv /usr/local/bin/uv
WORKDIR /srv
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev --no-cache --compile-bytecode --python /usr/local/bin/python3

FROM docker.io/library/python:3.13-slim-trixie@sha256:168d3a5d10f2152f8e8d77b6843ac82c22a846cfefeef7afdf9aa630404e82a7
ENV PATH=/srv/.venv/bin:$PATH PYTHONUNBUFFERED=1
WORKDIR /srv
COPY --from=build /srv/.venv ./.venv
COPY app ./app
# A fixed numeric user without write access to the application files.
USER 10001:10001
EXPOSE 8000
CMD ["uvicorn", "--factory", "app.main:run_app", "--host", "0.0.0.0", "--port", "8000", "--no-access-log", "--no-server-header"]
