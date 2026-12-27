#!/usr/bin/env bash
# Compila la versión con planes: solo lleva dentro el volumen I y habla con el servidor.
# Con «gratis» en lugar de la dirección sale la app gratis: sin cuentas, sin planes y solo con el volumen I.
#   herramientas/version_venta.sh gratis apk --release --target-platform android-arm64
# Trabaja sobre una copia; la versión personal no se toca.
#   herramientas/version_venta.sh https://su-dominio apk --release
# Con CIS_LECTOR=/ruta/modelo.tflite incluye el escáner en prueba con el lector propio, solo para la Dama de oro.
set -euo pipefail
servidor=${1:?Falta la dirección del servidor, por ejemplo https://su-dominio}
[[ $servidor == gratis || $servidor == https://* && $servidor != */ ]] || { echo "La dirección empieza por https:// y no termina en barra." >&2; exit 1; }
shift
if [[ $servidor == gratis ]]; then definir=CIS_GRATIS=true; CIS_LECTOR=; else definir=CIS_SERVIDOR=$servidor; fi
raiz=$(cd "$(dirname "$0")/.." && pwd)
copia=${CIS_COPIA:-$(mktemp -d)}/cis-venta
mkdir "$copia"
tar -C "$raiz" --exclude=./.git --exclude=./build --exclude=ephemeral --exclude=./servidor --exclude=./.claude --exclude=./CLAUDE.md --exclude=./mirouter.py --exclude=./herramientas --exclude='./assets/libro/volumen-[234]-*' --exclude=./assets/lector -cf - . | tar -C "$copia" -xf -
for f in libro lector; do grep '^v1-' "$raiz/assets/estudio/$f.txt" > "$copia/assets/estudio/$f.txt"; done
if grep -rlE '^(v[2-4]-|piloto-)' "$copia/assets"; then echo "Quedó texto de los volúmenes de pago dentro. Me detengo." >&2; exit 1; fi
if ls "$copia"/assets/libro/volumen-[234]-* 2>/dev/null; then echo "Quedaron capítulos de pago dentro. Me detengo." >&2; exit 1; fi
# «Foto del tablero», «Jugar en su tablero» y «Video de su partida» no se venden: su modelo se entrenó en parte con fotos de uso no comercial.
if [[ -n ${CIS_LECTOR:-} ]]; then
  [[ -f $CIS_LECTOR ]] || { echo "No encuentro el lector en $CIS_LECTOR." >&2; exit 1; }
  if [[ $(sha256sum < "$CIS_LECTOR") == f036c0618eaba4027c08db29703aba055d3ae37d38c009fa0f927e0b77bae72e* ]]; then echo "Ese es el modelo de uso no comercial. Me detengo." >&2; exit 1; fi
  mkdir -p "$copia/assets/lector"
  cp "$CIS_LECTOR" "$copia/assets/lector/modelo.tflite"
  lector=(--dart-define=CIS_LECTOR_PROPIO=true)
else
  [[ $servidor == gratis ]] || echo "Sin CIS_LECTOR: esta versión no lleva el escáner en prueba que anuncia la Dama de oro." >&2
  lector=()
  sed -i '\#^ *- assets/lector/$#d' "$copia/pubspec.yaml"
fi
if [[ -z ${CIS_LECTOR:-} ]] && { grep -q 'assets/lector' "$copia/pubspec.yaml" || find "$copia" -name '*.tflite' -not -path '*/.dart_tool/*' | grep .; }; then echo "Quedó el modelo de la foto dentro. Me detengo." >&2; exit 1; fi
cd "$copia"
# La app gratis no usa la cámara, el estado del teléfono ni el almacenamiento: quita esos permisos, que añaden otros paquetes.
if [[ $servidor == gratis ]]; then
  m=android/app/src/main/AndroidManifest.xml
  sed -i '/android.permission.CAMERA/d; s#^<manifest .*#<manifest xmlns:android="http://schemas.android.com/apk/res/android" xmlns:tools="http://schemas.android.com/tools">#' "$m"
  for p in CAMERA READ_PHONE_STATE READ_EXTERNAL_STORAGE WRITE_EXTERNAL_STORAGE; do sed -i "/^<manifest /a\    <uses-permission android:name=\"android.permission.$p\" tools:node=\"remove\"/>" "$m"; done
fi
flutter build "${@:-apk}" --dart-define="$definir" "${lector[@]}"
echo "Listo en $copia/build"
