#!/usr/bin/env bash
# Comprueba con PKHeX la legalidad de lo que genera el Paseo (Pokéwalker de HGSS):
# los Pokémon capturados (27 rutas × 6 ranuras × 3 entrenadores) y el Pokémon que pasea
# tras volver (EXP, nivel y amistad), pasando cada archivo `.pk4` por `LegalityAnalysis`.
#
#   tool/check_pokewalker_pkhex.sh
#
# Requiere .NET SDK 10 y PKHeX en .ref/PKHeX (ver tools/pkhex_oracle/README.md).
# Con el oráculo compilado, `dart test test/pokewalker_oracle_test.dart` también lo ejecuta solo.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export NUGET_PACKAGES="$ROOT/.ref/nuget" DOTNET_CLI_HOME="$ROOT/.scratch/dotnet-home"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 TMPDIR="$ROOT/.scratch/tmp"
export PUB_CACHE="${PUB_CACHE:-$ROOT/.pub-cache}"
mkdir -p "$TMPDIR"
dotnet build "$ROOT/tools/pkhex_oracle" -c Release -o "$ROOT/.scratch/oracle-bin" -v quiet -nologo >/dev/null
cd "$ROOT/packages/pkcore"
POKEWALKER_ORACLE_DLL="$ROOT/.scratch/oracle-bin/PkhexOracle.dll" dart test test/pokewalker_oracle_test.dart
