#!/usr/bin/env bash
# Crea, dentro de un directorio con los archivos de un release, copias con nombre
# fijo (sin versión) de cada binario, para que los enlaces
#   https://github.com/Rodriqe/PKArkTools/releases/latest/download/<nombre fijo>
# no caduquen nunca. Los archivos con versión se quedan como están.
#
#   tool/stable_assets.sh dist
#
# Lo usan el trabajo `release` de ci.yml y stable-assets.yml (releases ya
# publicados). No toca firmas ni secretos: solo copia archivos.
set -euo pipefail
dir="${1:?usage: stable_assets.sh <dir>}"
cd "$dir"

stable() {  # stable <patrón del archivo con versión> <nombre fijo>
  local files=( $1 )
  if [ "${#files[@]}" -ne 1 ] || [ ! -f "${files[0]}" ]; then
    echo "::error::expected exactly one file for '$1', found ${#files[@]} (${files[*]})"
    exit 1
  fi
  cp "${files[0]}" "$2"
  echo "  ${files[0]} -> $2"
}

stable 'PKArkTools-v*.apk'                                PKArkTools.apk
stable 'PKArkTools-*-macos.dmg'                    PKArkTools-macos.dmg
stable 'PKArkTools-*-macos.zip'                    PKArkTools-macos.zip
stable 'PKArkTools-*-windows-x64-setup.exe'        PKArkTools-windows-setup.exe
stable 'PKArkTools-*-windows-x64.zip'              PKArkTools-windows-x64.zip
stable 'PKArkTools-*-linux-x64.tar.gz'             PKArkTools-linux-x64.tar.gz
stable 'PKArkTools-*-ios-unsigned.ipa'             PKArkTools-ios.ipa
