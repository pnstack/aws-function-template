#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FUNCTIONS_DIR="${ROOT_DIR}/functions"
DIST_DIR="${ROOT_DIR}/dist"

mkdir -p "${DIST_DIR}"

function npm_install() {
  if [ -f package-lock.json ]; then
    npm ci
  else
    npm install
  fi
}

function pip_install() {
  if command -v python3 >/dev/null 2>&1; then
    python3 -m pip "$@"
  else
    python -m pip "$@"
  fi
}

function package_node() {
  local dir="$1"
  local name="$2"
  local zip_path="${DIST_DIR}/${name}.zip"
  local tmp_dir

  tmp_dir="$(mktemp -d)"
  cp "${dir}/package.json" "${tmp_dir}/package.json"
  if [ -f "${dir}/package-lock.json" ]; then
    cp "${dir}/package-lock.json" "${tmp_dir}/package-lock.json"
  fi

  if [ -d "${dir}/build" ]; then
    cp -r "${dir}/build" "${tmp_dir}/build"
  else
    cp -r "${dir}/src" "${tmp_dir}/src"
  fi

  pushd "${tmp_dir}" >/dev/null
  npm_install >/dev/null
  npm prune --omit=dev >/dev/null
  zip -r "${zip_path}" . >/dev/null
  popd >/dev/null

  rm -rf "${tmp_dir}"
  echo "Packaged ${name} -> ${zip_path}"
}

function package_python() {
  local dir="$1"
  local name="$2"
  local zip_path="${DIST_DIR}/${name}.zip"
  local tmp_dir

  tmp_dir="$(mktemp -d)"
  cp -r "${dir}/src/." "${tmp_dir}/"

  if [ -f "${dir}/requirements.txt" ]; then
    pip_install install -r "${dir}/requirements.txt" -t "${tmp_dir}" >/dev/null
  elif [ -f "${dir}/pyproject.toml" ]; then
    pushd "${dir}" >/dev/null
    pip_install install . -t "${tmp_dir}" >/dev/null
    popd >/dev/null
  fi

  pushd "${tmp_dir}" >/dev/null
  zip -r "${zip_path}" . >/dev/null
  popd >/dev/null

  rm -rf "${tmp_dir}"
  echo "Packaged ${name} -> ${zip_path}"
}

function package_go() {
  local dir="$1"
  local name="$2"
  local zip_path="${DIST_DIR}/${name}.zip"
  local tmp_dir

  tmp_dir="$(mktemp -d)"
  pushd "${dir}" >/dev/null
  go mod download >/dev/null
  CGO_ENABLED=0 GOOS=linux GOARCH=arm64 go build -o "${tmp_dir}/bootstrap" ./src
  popd >/dev/null

  chmod +x "${tmp_dir}/bootstrap"

  pushd "${tmp_dir}" >/dev/null
  zip -r "${zip_path}" . >/dev/null
  popd >/dev/null

  rm -rf "${tmp_dir}"
  echo "Packaged ${name} -> ${zip_path}"
}

function package_rust() {
  local dir="$1"
  local name="$2"
  local zip_path="${DIST_DIR}/${name}.zip"
  local tmp_dir
  local target_dir
  local bin_path

  tmp_dir="$(mktemp -d)"
  target_dir="${dir}/target/release"
  bin_path="${target_dir}/bootstrap"

  pushd "${dir}" >/dev/null
  cargo build --release
  popd >/dev/null

  if [ ! -f "${bin_path}" ]; then
    echo "No bootstrap binary found for ${name} at ${bin_path}" >&2
    exit 1
  fi

  cp "${bin_path}" "${tmp_dir}/bootstrap"
  chmod +x "${tmp_dir}/bootstrap"

  pushd "${tmp_dir}" >/dev/null
  zip -r "${zip_path}" . >/dev/null
  popd >/dev/null

  rm -rf "${tmp_dir}"
  echo "Packaged ${name} -> ${zip_path}"
}

function package_java() {
  local dir="$1"
  local name="$2"
  local zip_path="${DIST_DIR}/${name}.zip"
  local tmp_dir
  local jar_path

  pushd "${dir}" >/dev/null
  mvn -q -DskipTests package
  jar_path="$(ls -1 target/*-shaded.jar 2>/dev/null | head -n1 || true)"
  if [ -z "${jar_path}" ]; then
    jar_path="$(ls -1 target/*.jar 2>/dev/null | grep -v "original-" | head -n1 || true)"
  fi
  popd >/dev/null

  if [ -z "${jar_path}" ]; then
    echo "No JAR found for ${name}" >&2
    exit 1
  fi

  tmp_dir="$(mktemp -d)"
  pushd "${tmp_dir}" >/dev/null
  jar xf "${dir}/${jar_path}"
  zip -r "${zip_path}" . >/dev/null
  popd >/dev/null

  rm -rf "${tmp_dir}"
  echo "Packaged ${name} -> ${zip_path}"
}

function build_if_needed() {
  local dir="$1"

  if [ -f "${dir}/package.json" ]; then
    pushd "${dir}" >/dev/null
    npm_install >/dev/null
    npm run build --if-present >/dev/null
    popd >/dev/null
  fi
}

function package_one() {
  local name="$1"
  local dir="${FUNCTIONS_DIR}/${name}"

  if [ ! -d "${dir}" ]; then
    echo "Function not found: ${name}" >&2
    exit 1
  fi

  if [ -f "${dir}/tsconfig.json" ]; then
    build_if_needed "${dir}"
    package_node "${dir}" "${name}"
    return
  fi

  if [ -f "${dir}/package.json" ]; then
    build_if_needed "${dir}"
    package_node "${dir}" "${name}"
    return
  fi

  if [ -f "${dir}/requirements.txt" ] || [ -f "${dir}/pyproject.toml" ] || [ -f "${dir}/src/handler.py" ]; then
    package_python "${dir}" "${name}"
    return
  fi

  if [ -f "${dir}/Cargo.toml" ]; then
    package_rust "${dir}" "${name}"
    return
  fi

  if [ -f "${dir}/go.mod" ]; then
    package_go "${dir}" "${name}"
    return
  fi

  if [ -f "${dir}/pom.xml" ]; then
    package_java "${dir}" "${name}"
    return
  fi

  echo "Unknown function type: ${name}" >&2
  exit 1
}

if [ $# -gt 0 ]; then
  package_one "$1"
  exit 0
fi

for dir in "${FUNCTIONS_DIR}"/*; do
  if [ -d "${dir}" ]; then
    package_one "$(basename "${dir}")"
  fi
done
