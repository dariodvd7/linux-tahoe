#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
[[ "$(uname)" == "Darwin" ]] && SUDO="" || SUDO="sudo"

echo "==> Copiando config al volumen Docker..."
$SUDO docker run --rm --platform linux/amd64 \
  -v tahoe-build:/build \
  -v "$PROJECT_ROOT/build":/source \
  debian:trixie bash -c "rm -rf /build/auto /build/config && cp -r /source/. /build/"

echo "==> Iniciando build de Linux Tahoe..."
$SUDO docker compose -f "$PROJECT_ROOT/docker/docker-compose.yml" run --rm linux-tahoe-builder bash -c "
    set -e -o pipefail
    cd /build
    ./auto/config
    lb build 2>&1 | tee build.log
    ls /build/*.iso >/dev/null 2>&1 || { echo '[ERROR] lb build no generó la ISO: ver build/build.log'; exit 1; }
"

echo "==> Copiando ISO al host..."
$SUDO docker run --rm --platform linux/amd64 \
  -v tahoe-build:/build \
  -v "$PROJECT_ROOT/build":/output \
  debian:trixie bash -c "cp /build/build.log /output/ 2>/dev/null; cp /build/*.iso /output/ 2>/dev/null || true"

echo "==> Build finalizado."
ls -lh "$PROJECT_ROOT/build/"*.iso 2>/dev/null || echo "(No se encontró ISO)"
