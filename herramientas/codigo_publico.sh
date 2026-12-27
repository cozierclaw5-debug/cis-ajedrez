#!/usr/bin/env bash
# Prepara el código que hay que publicar con cada versión de venta, porque la app lleva licencia GPL-3.0.
# Lleva lo mismo que la app gratuita: el programa y el volumen I. Se detiene si queda algo de pago o privado.
#   herramientas/codigo_publico.sh CARPETA_DE_SALIDA
set -euo pipefail
salida=$(cd "${1:?Falta la carpeta de salida}" && pwd)
raiz=$(cd "$(dirname "$0")/.." && pwd)
version=$(sed -n 's/^version: *\([^+ ]*\).*/\1/p' "$raiz/pubspec.yaml")
nombre=cis-$version-codigo
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
copia=$tmp/$nombre; mkdir "$copia"
# Solo lo que está en git: así no entran claves, motores descargados ni restos de compilar.
git -C "$raiz" archive HEAD -- LICENSE AVISO.md publico pubspec.yaml pubspec.lock analysis_options.yaml .gitignore .metadata lib assets android linux windows native \
  herramientas/descargar_motor.sh herramientas/compilar_lector.sh herramientas/version_venta.sh herramientas/codigo_publico.sh | tar -C "$copia" -xf -
mv "$copia"/publico/* "$copia"/ && rmdir "$copia/publico"
rm -rf "$copia"/assets/libro/volumen-[234]-* "$copia/assets/lector" "$copia/android/build"
sed -i '\#^ *- assets/lector/$#d' "$copia/pubspec.yaml"
for f in libro lector; do grep '^v1-' "$raiz/assets/estudio/$f.txt" > "$copia/assets/estudio/$f.txt"; done
malo=$(find "$copia" \( -name 'volumen-[234]-capitulo*' -o -name '*.tflite' -o -name '*.keystore' -o -name '*.jks' -o -name 'key.properties' -o -name '.env*' \) -print; grep -lE '^(v[234]-|piloto-)' "$copia"/assets/estudio/* || true)
[[ -z $malo ]] || { echo "Quedó algo que no se publica. Me detengo:" >&2; echo "$malo" >&2; exit 1; }
tar -C "$tmp" -czf "$salida/$nombre.tar.gz" "$nombre"
echo "Listo: $salida/$nombre.tar.gz"
echo "Súbalo a un lugar público, junto a la versión, y ponga ese enlace en CODIGO_FUENTE, en servidor/datos-del-titular.json."
