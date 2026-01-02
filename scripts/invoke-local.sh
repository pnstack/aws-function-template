
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FUNCTION_KEY="${1:-hello-ts}"
FUNCTION_DIR="${ROOT_DIR}/functions/${FUNCTION_KEY}"

if [ ! -d "${FUNCTION_DIR}" ]; then
  echo "Function not found: ${FUNCTION_KEY}" >&2
  exit 1
fi

HANDLER_PATH=""
if [ -f "${FUNCTION_DIR}/build/handler.js" ]; then
  HANDLER_PATH="${FUNCTION_DIR}/build/handler"
elif [ -f "${FUNCTION_DIR}/src/handler.js" ]; then
  HANDLER_PATH="${FUNCTION_DIR}/src/handler"
else
  echo "Local invoke only supports Node.js handlers at build/handler.js or src/handler.js" >&2
  exit 1
fi

node - <<NODE
const { handler } = require("${HANDLER_PATH}");
const event = { queryStringParameters: { name: "World" } };
const context = { awsRequestId: "local-req-001" };
handler(event, context)
  .then(res => console.log("Local response:", JSON.stringify(res, null, 2)))
  .catch(err => { console.error(err); process.exit(1); });
NODE
