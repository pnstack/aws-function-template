
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${ROOT_DIR}/infra"
FUNCTION_KEY="${1:-hello-ts}"
PATH_SUFFIX="${2:-/${FUNCTION_KEY}}"

API_ENDPOINT="$(cd "${INFRA_DIR}" && terraform output -raw http_api_endpoint 2>/dev/null || true)"
if [ -z "${API_ENDPOINT}" ] || [ "${API_ENDPOINT}" = "null" ]; then
  echo "HTTP API endpoint not found. Enable http api and apply terraform." >&2
  exit 1
fi

curl -sS -X GET "${API_ENDPOINT}${PATH_SUFFIX}"
echo ""
