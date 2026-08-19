#!/usr/bin/env bash
# Bring up a local MongoDB instance for the hotel reservations API.
# Idempotent: exits early if mongod is already responding, otherwise starts a
# forked (daemonized) mongod and waits until it is ready to accept connections.
set -euo pipefail

DATA_DIR="${MONGO_DATA_DIR:-$HOME/.local/share/mongodb/data}"
LOG_DIR="${MONGO_LOG_DIR:-$HOME/.local/share/mongodb/log}"
PORT="${MONGO_PORT:-27017}"

mkdir -p "$DATA_DIR" "$LOG_DIR"

if mongosh --quiet --port "$PORT" --eval 'db.runCommand({ ping: 1 })' >/dev/null 2>&1; then
  echo "MongoDB already running on port ${PORT}."
  exit 0
fi

# Remove a stale lock left behind by an unclean shutdown (no live mongod is listening).
rm -f "$DATA_DIR/mongod.lock" 2>/dev/null || true

mongod \
  --dbpath "$DATA_DIR" \
  --bind_ip 127.0.0.1 \
  --port "$PORT" \
  --logpath "$LOG_DIR/mongod.log" \
  --fork

for _ in $(seq 1 30); do
  if mongosh --quiet --port "$PORT" --eval 'db.runCommand({ ping: 1 })' >/dev/null 2>&1; then
    echo "MongoDB is ready on port ${PORT}."
    exit 0
  fi
  sleep 1
done

echo "MongoDB failed to become ready; see ${LOG_DIR}/mongod.log" >&2
exit 1
