
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${ROOT_DIR}/infra"
FUNCTION_KEY="${1:-hello-ts}"
AWS_REGION="${AWS_REGION:-}"

if [ -z "${AWS_REGION}" ]; then
  AWS_REGION="$(cd "${INFRA_DIR}" && terraform output -raw aws_region 2>/dev/null || true)"
fi

if [ -z "${AWS_REGION}" ] || [ "${AWS_REGION}" = "null" ]; then
  AWS_REGION="ap-southeast-1"
fi

FUNCTION_NAME="${FUNCTION_KEY}"
if terraform -chdir="${INFRA_DIR}" output -json lambda_function_names >/dev/null 2>&1; then
  FUNCTION_NAME="$(terraform -chdir="${INFRA_DIR}" output -json lambda_function_names | node -e "const fs=require('fs');const d=JSON.parse(fs.readFileSync(0,'utf8'));console.log(d['${FUNCTION_KEY}']||'${FUNCTION_KEY}')")"
fi

aws logs tail "/aws/lambda/${FUNCTION_NAME}" --follow --since 1h --region "${AWS_REGION}"
