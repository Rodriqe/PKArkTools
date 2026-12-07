#!/usr/bin/env bash
# Regenera las dos tablas de plantillas del legalizador/Living Dex desde PKHeX: la normal
# (huevo antes que estático antes que salvaje) y la «sin huevo» (salvaje antes que estático).
#
#   tool/gen_living_dex_all.sh
#
# Requiere .NET SDK 10 y PKHeX en .ref/PKHeX (ver tools/pkhex_oracle/README.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export NUGET_PACKAGES="$ROOT/.ref/nuget" DOTNET_CLI_HOME="$ROOT/.scratch/dotnet-home"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 TMPDIR="$ROOT/.scratch/tmp"
G="$ROOT/packages/pkcore/lib/src/data/generated"
mkdir -p "$ROOT/.scratch/ldex" "$ROOT/.scratch/ldex_noegg" "$TMPDIR"
dotnet build "$ROOT/tools/pkhex_oracle" -c Release -o "$ROOT/.scratch/oracle-bin" -v quiet -nologo >/dev/null
dotnet "$ROOT/.scratch/oracle-bin/PkhexOracle.dll" livingdex "$ROOT/.scratch/ldex" 2> "$ROOT/.scratch/ldex.log"
python3 "$ROOT/tool/gen_living_dex_data.py" "$ROOT/.scratch/ldex/livingdex.jsonl" "$G/living_dex_data.dart"
LDEX_NOEGG=1 dotnet "$ROOT/.scratch/oracle-bin/PkhexOracle.dll" livingdex "$ROOT/.scratch/ldex_noegg" 2> "$ROOT/.scratch/ldex_noegg.log"
python3 "$ROOT/tool/gen_living_dex_noegg.py" "$ROOT/.scratch/ldex_noegg/livingdex_noegg.jsonl" "$G/living_dex_data.dart" "$G/living_dex_noegg_data.dart"
