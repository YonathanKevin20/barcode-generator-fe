#!/bin/bash
set -e

export MY_UID=$(id -u)
export MY_GID=$(id -g)
docker compose run --rm app bun install --frozen-lockfile --ignore-scripts
docker compose run --rm app bun run build
docker compose up -d --force-recreate app

# Health gate: fail loudly if the app never comes back up after the deploy.
for i in $(seq 1 30); do
  if curl -fs -o /dev/null http://localhost:3000/; then
    exit 0
  fi
  sleep 2
done
echo "Deploy failed: app did not answer on http://localhost:3000/ within 60s." >&2
exit 1
