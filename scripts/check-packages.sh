#!/bin/bash
# Verifica que todos los paquetes de las listas existan en Debian 13 (trixie)
# sin correr el build completo. Tarda uno o dos minutos.
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
[[ "$(uname)" == "Darwin" ]] && SUDO="" || SUDO="sudo"

$SUDO docker run --rm --platform linux/amd64 \
  -v "$PROJECT_ROOT/build/config/package-lists":/lists:ro \
  debian:trixie bash -c '
    set -e
    cat > /etc/apt/sources.list.d/debian.sources <<SRC
Types: deb
URIs: http://deb.debian.org/debian
Suites: trixie trixie-updates
Components: main contrib non-free non-free-firmware
Signed-By: /usr/share/keyrings/debian-archive-keyring.gpg
SRC
    apt-get update -qq
    missing=0
    for pkg in $(cat /lists/*.list.chroot | sed "s/#.*//" | tr -s " \t" "\n" | sort -u); do
        if [ -z "$(apt-cache policy "$pkg" | grep Candidate | grep -v none)" ]; then
            echo "FALTA: $pkg"; missing=1
        fi
    done
    for pkg in qt6-style-kvantum qt-style-kvantum; do
        apt-cache policy "$pkg" | grep -q "Candidate: [0-9]" && echo "Kvantum disponible como: $pkg"
    done
    [ $missing -eq 0 ] && echo "OK: todos los paquetes existen en trixie" || exit 1
  '
