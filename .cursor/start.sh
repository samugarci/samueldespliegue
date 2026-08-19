#!/usr/bin/env bash
# Cloud Agent "start" command for the hotel reservations API.
#
# Runs on every container boot. It first ensures a local MongoDB is up, then
# execs the API server in the foreground so this start process stays attached
# (a detached/forked server would be reaped once start returns). The app reads
# DATABASE and PORT from the environment; dotenv does not override values that
# are already set, so the values exported here take precedence over the
# committed .env, pointing the API at the local database.
set -euo pipefail

cd "$(dirname "$0")/.."

bash .cursor/start-mongo.sh

export DATABASE="${DATABASE:-mongodb://127.0.0.1:27017/reservas}"
export PORT="${PORT:-3000}"

echo "Starting API on port ${PORT} (DATABASE=${DATABASE})"
exec node index.js
