#!/usr/bin/env bash
# Descarga los ejecutables oficiales de Stockfish 19 y los coloca donde los espera la app.
# Uso: herramientas/descargar_motor.sh [android] [linux] [windows]
set -euo pipefail
cd "$(dirname "$0")/.."
base=https://github.com/official-stockfish/Stockfish/releases/download/sf_19
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

bajar() { # archivo, sha256, destino
  curl -fsSL -o "$tmp/$1" "$base/$1"
  echo "$2  $tmp/$1" | sha256sum -c -
  mkdir -p "$tmp/x" "$(dirname "$3")"
  case $1 in
    # Git Bash, en Windows, no trae unzip; 7z sí está en las máquinas de GitHub.
    *.zip) if command -v unzip >/dev/null; then unzip -q "$tmp/$1" -d "$tmp/x"; else 7z x -bso0 -bsp0 -o"$tmp/x" "$tmp/$1"; fi ;;
    *) tar xzf "$tmp/$1" -C "$tmp/x" ;;
  esac
  local nombre=${1%.tar.gz}
  nombre=${nombre%.zip}
  [[ $1 == *.zip ]] && nombre+=.exe
  install -m 755 "$tmp/x/stockfish/$nombre" "$3"
  rm -rf "$tmp/x"
}

for sistema in "${@:-android}"; do
  case $sistema in
    android) bajar stockfish-android-arm64-universal.tar.gz ebb24051aa4a222b4daaf049b882ecf1163d370c128fe02316602643f4d5e426 android/app/src/main/jniLibs/arm64-v8a/libstockfish.so
      # Si pidiera bibliotecas que Android no trae, como libc++_shared.so, no arrancaría en el teléfono. Pasó en la 0.4.
      if readelf -d android/app/src/main/jniLibs/arm64-v8a/libstockfish.so 2>/dev/null | grep NEEDED; then echo 'El motor no es autónomo.' >&2; exit 1; fi ;;
    linux) bajar stockfish-linux-x86-64-universal.tar.gz 9defc0d4e55d49c65a6d042f3e571a39fcea499ade6dbe741b53b8c65e03611f linux/motor/stockfish ;;
    windows) bajar stockfish-windows-x86-64-universal.zip 3c8bf1f9ea66a09350a40df4f632288285ac206d99f33ab5842c408fc30b48a7 windows/motor/stockfish.exe ;;
    *) echo "Sistema desconocido: $sistema" >&2; exit 1 ;;
  esac
done
