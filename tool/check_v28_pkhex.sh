#!/usr/bin/env bash
# Comprueba con PKHeX lo nuevo de la 2.8 que crea o cambia Pokémon: cada huevo (`egg_*`) y cada Pokémon recién
# eclosionado (`hat_*`) de la Guardería en Gen 3–9, y cada Pokémon al que el RNG le cambia la naturaleza (`rng_*`),
# releídos de saves de ejemplo. Todos pasan por `LegalityAnalysis`. Debe salir 0 inválidos.
#
#   tool/check_v28_pkhex.sh            # resumen
#   tool/check_v28_pkhex.sh --detail   # además cada Pokémon inválido
#
# Requiere .NET SDK 10 y PKHeX en .ref/PKHeX (ver tools/pkhex_oracle/README.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export NUGET_PACKAGES="$ROOT/.ref/nuget" DOTNET_CLI_HOME="$ROOT/.scratch/dotnet-home"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 TMPDIR="$ROOT/.scratch/tmp"
export PUB_CACHE="${PUB_CACHE:-$ROOT/.pub-cache}"
OUT="$ROOT/.scratch/v28_oracle"
rm -rf "$OUT" && mkdir -p "$OUT/pk" "$TMPDIR"
dotnet build "$ROOT/tools/pkhex_oracle" -c Release -o "$ROOT/.scratch/oracle-bin" -v quiet -nologo >/dev/null
(cd "$ROOT/packages/pkcore" && V28_ORACLE_OUT="$OUT/pk" dart test test/v28_egg_test.dart test/v28_rng_test.dart 2>&1 | tail -3)
dotnet "$ROOT/.scratch/oracle-bin/PkhexOracle.dll" legal "$OUT/pk" "$OUT/legal.jsonl"
python3 - "$OUT/legal.jsonl" "${1:-}" <<'PY'
import collections, json, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
detail = sys.argv[2] == '--detail'
names = {'egg': 'Huevo de la Guardería', 'hat': 'Eclosionado de la Guardería', 'rng': 'RNG: naturaleza cambiada'}
tot = collections.Counter(); bad = collections.Counter(); why = collections.Counter()
for r in rows:
    kind = r['file'].split('_')[0]
    tot[kind] += 1
    if not r['valid']:
        bad[kind] += 1
        for i in r.get('issues', []):
            if i.startswith('Invalid'):
                why[i.split(':', 1)[1]] += 1
        if detail:
            print('  ' + r['file'] + ': ' + '; '.join(i for i in r.get('issues', []) if i.startswith('Invalid')) + r.get('error', '') + ' ' + r.get('report', '')[:200])
for k in sorted(tot):
    print(f'{names.get(k, k)} ({k}): {tot[k]} Pokémon, {bad[k]} inválidos')
print(f'TOTAL: {sum(tot.values())} Pokémon, {sum(bad.values())} inválidos para PKHeX')
for w, n in why.most_common(15):
    print(f'   {n:5d}  {w}')
sys.exit(1 if sum(bad.values()) else 0)
PY
