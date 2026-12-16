#!/usr/bin/env sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
elif command -v docker-compose >/dev/null 2>&1; then
  COMPOSE="docker-compose"
else
  if command -v ruby >/dev/null 2>&1; then
    ruby -ryaml -e 'YAML.load_file("docker-compose.yml")'
  else
    echo "ERROR: Docker Compose or Ruby YAML support is required." >&2
    exit 1
  fi
fi

if [ -n "${COMPOSE:-}" ]; then
  eval "$COMPOSE config >/dev/null"
fi

grep -Eiq '127\.0\.0\.1:(3333|8080|1025|8025)' docker-compose.yml

if grep -RniE '<(form|input)|type=[\"'\"']password|name=[\"'\"'](password|pass)' templates config; then
  echo "ERROR: credential-entry markup found in lab templates." >&2
  exit 1
fi

grep -Fq '{{.URL}}' templates/awareness-email.html
grep -Fq 'No password or' templates/landing-page.html

echo "Lab validation passed."
