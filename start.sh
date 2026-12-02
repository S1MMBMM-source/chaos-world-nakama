#!/bin/sh
set -eu

: "${DATABASE_URL:?Missing DATABASE_URL environment variable}"
: "${NAKAMA_SERVER_KEY:?Missing NAKAMA_SERVER_KEY environment variable}"
: "${SESSION_ENCRYPTION_KEY:?Missing SESSION_ENCRYPTION_KEY environment variable}"
: "${RUNTIME_HTTP_KEY:?Missing RUNTIME_HTTP_KEY environment variable}"

# Nakama expects user:password@host:port/database, while Render provides
# a standard postgres:// URL. Remove only the scheme; keep the rest intact.
case "$DATABASE_URL" in
  postgres://*) DB_ADDRESS="${DATABASE_URL#postgres://}" ;;
  postgresql://*) DB_ADDRESS="${DATABASE_URL#postgresql://}" ;;
  *)
    echo "DATABASE_URL must start with postgres:// or postgresql://" >&2
    exit 1
    ;;
esac

# Apply Nakama's schema migrations before starting the game server.
/nakama/nakama migrate up --database.address "$DB_ADDRESS"

# Render routes public HTTP and WebSocket traffic to $PORT (normally 10000).
# Keep Nakama's admin console bound to loopback; do not expose it publicly.
exec /nakama/nakama \
  --name chaos-world \
  --database.address "$DB_ADDRESS" \
  --socket.address 0.0.0.0 \
  --socket.port "${PORT:-10000}" \
  --console.address 127.0.0.1 \
  --console.port 7351 \
  --socket.server_key "$NAKAMA_SERVER_KEY" \
  --session.encryption_key "$SESSION_ENCRYPTION_KEY" \
  --runtime.http_key "$RUNTIME_HTTP_KEY" \
  --logger.level INFO
