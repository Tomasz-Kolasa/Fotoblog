FROM python:3.14-slim

ENV POETRY_VIRTUALENVS_CREATE=false \
    POETRY_NO_INTERACTION=1

# install Chromium + ChromeDriver for SeleniumLibrary
RUN apt-get update && apt-get install -y --no-install-recommends \
    chromium \
    chromium-driver \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

RUN pip install --no-cache-dir poetry

# Copy dependency files and install packages from pyproject.toml / poetry.lock
COPY pyproject.toml poetry.lock* ./
RUN poetry install --no-root

COPY . .

RUN mkdir -p /app/results

CMD ["robot", "--outputdir", "results", "tests"]