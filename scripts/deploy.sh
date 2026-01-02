
#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFRA_DIR="${ROOT_DIR}/infra"

bash "${ROOT_DIR}/scripts/package.sh"
node "${ROOT_DIR}/scripts/sync-terraform.js"

pushd "${INFRA_DIR}" >/dev/null
terraform init >/dev/null
terraform apply -auto-approve "$@"
popd >/dev/null
