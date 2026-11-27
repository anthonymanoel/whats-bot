#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV_FILE="${SCRIPT_DIR}/.env"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "Error: $ENV_FILE not found. Copy .env.example to .env and configure it." >&2
  exit 1
fi

set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

API_BASE="${EVOLUTION_API_URL:-http://127.0.0.1:8080}"
INSTANCE="${WHATSAPP_INSTANCE:-digest}"
NUMBER="${WHATSAPP_NUMBER:-}"
API_KEY="${AUTHENTICATION_API_KEY:-}"

if [[ -z "$API_KEY" ]]; then
  echo "Error: AUTHENTICATION_API_KEY is empty in $ENV_FILE" >&2
  exit 1
fi

usage() {
  cat <<'EOF'
Usage:
  send_whatsapp.sh --status                  Check WhatsApp instance connection state
  send_whatsapp.sh --create                  Create the Evolution API instance (if missing)
  send_whatsapp.sh --file /path/to/msg.txt   Send message text from a file
  send_whatsapp.sh "Message text"            Send message text directly
  echo "Message" | send_whatsapp.sh -        Read message text from stdin
EOF
}

if [[ $# -eq 0 ]]; then
  usage >&2
  exit 1
fi

case "$1" in
  --status)
    curl -sS --fail-with-body \
      -H "apikey: ${API_KEY}" \
      "${API_BASE}/instance/connectionState/${INSTANCE}"
    echo
    exit 0
    ;;
  --create)
    curl -sS --fail-with-body -X POST \
      -H "Content-Type: application/json" \
      -H "apikey: ${API_KEY}" \
      -d "{\"instanceName\":\"${INSTANCE}\",\"integration\":\"WHATSAPP-BAILEYS\",\"qrcode\":true}" \
      "${API_BASE}/instance/create"
    echo
    exit 0
    ;;
  --file)
    if [[ $# -lt 2 || ! -f "$2" ]]; then
      echo "Error: --file requires an existing file path" >&2
      exit 1
    fi
    MESSAGE="$(cat "$2")"
    ;;
  -)
    MESSAGE="$(cat)"
    ;;
  -h|--help)
    usage
    exit 0
    ;;
  *)
    MESSAGE="$*"
    ;;
esac

if [[ -z "$NUMBER" ]]; then
  echo "Error: WHATSAPP_NUMBER is empty in $ENV_FILE" >&2
  exit 1
fi

if [[ -z "$MESSAGE" ]]; then
  echo "Error: message text is empty" >&2
  exit 1
fi

PAYLOAD="$(python3 -c '
import json, sys
print(json.dumps({
    "number": sys.argv[1],
    "text": sys.stdin.read(),
    "linkPreview": False,
}))
' "$NUMBER" <<< "$MESSAGE")"

curl -sS --fail-with-body -X POST \
  -H "Content-Type: application/json" \
  -H "apikey: ${API_KEY}" \
  -d "$PAYLOAD" \
  "${API_BASE}/message/sendText/${INSTANCE}"
echo
