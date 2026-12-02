
#!/bin/sh
set -eu

: "${DATABASE_URL:?Missing DATABASE_URL}"
: "${NAKAMA_SERVER_KEY:?Missing NAKAMA_SERVER_KEY}"
: "${SESSION_ENCRYPTION_KEY:?Missing SESSION_ENCRYPTION_KEY}"
: "${RUNTIME_HTTP_KEY:?Missing RUNTIME_HTTP_KEY}"
: "${NAKAMA_CONSOLE_USERNAME:?Missing console username}"
: "${NAKAMA_CONSOLE_PASSWORD:?Missing console password}"
: "${NAKAMA_CONSOLE_SIGNING_KEY:?Missing console signing key}"
: "${SESSION_REFRESH_ENCRYPTION_KEY:?Missing refresh encryption key}"

case "$DATABASE_URL" in
  postgres://*) DB_ADDRESS="${DATABASE_URL#postgres://}" ;;
  postgresql://*) DB_ADDRESS="${DATABASE_URL#postgresql://}" ;;
  *)
    echo "Invalid DATABASE_URL" >&2
    exit 1
    ;;
esac

/nakama/nakama migrate up --database.address "$DB_ADDRESS"

exec /nakama/nakama \
  --name chaos-world \
  --database.address "$DB_ADDRESS" \
  --socket.address 0.0.0.0 \
  --socket.port "${PORT:-10000}" \
  --console.address 127.0.0.1 \
  --console.port 7351 \
  --console.username "$NAKAMA_CONSOLE_USERNAME" \
  --console.password "$NAKAMA_CONSOLE_PASSWORD" \
  --console.signing_key "$NAKAMA_CONSOLE_SIGNING_KEY" \
  --socket.server_key "$NAKAMA_SERVER_KEY" \
  --session.encryption_key "$SESSION_ENCRYPTION_KEY" \
  --session.refresh_encryption_key "$SESSION_REFRESH_ENCRYPTION_KEY" \
  --runtime.http_key "$RUNTIME_HTTP_KEY" \
  --logger.level INFO
