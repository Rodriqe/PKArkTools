#!/usr/bin/env bash
# Comprueba con PKHeX lo nuevo de la 2.6: cada Pokémon roto del corpus que el legalizador arregla y
# cada Pokémon que crea el constructor de sets (Showdown), releídos de saves de ejemplo de Gen 1–9,
# pasan por `LegalityAnalysis`. Debe salir 0 inválidos.
#
#   tool/check_v26_pkhex.sh                 # todo
#   V26_GAMES=pt,sv V26_COUNT=20 tool/check_v26_pkhex.sh   # un subconjunto
#   tool/check_v26_pkhex.sh --detail        # además cada Pokémon inválido
#
# Requiere .NET SDK 10 y PKHeX en .ref/PKHeX (ver tools/pkhex_oracle/README.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export NUGET_PACKAGES="$ROOT/.ref/nuget" DOTNET_CLI_HOME="$ROOT/.scratch/dotnet-home"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 TMPDIR="$ROOT/.scratch/tmp"
export PUB_CACHE="${PUB_CACHE:-$ROOT/.pub-cache}"
OUT="$ROOT/.scratch/v26_oracle"
rm -rf "$OUT" && mkdir -p "$OUT/pk" "$TMPDIR"
dotnet build "$ROOT/tools/pkhex_oracle" -c Release -o "$ROOT/.scratch/oracle-bin" -v quiet -nologo >/dev/null
(cd "$ROOT/packages/pkcore" && V26_ORACLE_OUT="$OUT/pk" dart test test/v26_oracle_test.dart test/v26_sets_oracle_test.dart 2>&1 | tail -5)
dotnet "$ROOT/.scratch/oracle-bin/PkhexOracle.dll" legal "$OUT/pk" "$OUT/legal.jsonl"
python3 - "$OUT/legal.jsonl" "$OUT/pk" "${1:-}" <<'PY'
import collections, glob, json, os, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
detail = sys.argv[3] == '--detail'
tot = collections.Counter(); bad = collections.Counter(); why = collections.Counter()
for r in rows:
    f = r['file']
    parts = f.split('_')
    kind = parts[0]            # lz = legalizado, set = creado desde un set
    key = kind + ':' + parts[1]
    tot[key] += 1
    if not r['valid']:
        bad[key] += 1
        for i in r.get('issues', []):
            if i.startswith('Invalid'):
                why[i.split(':', 1)[1]] += 1
        if detail:
            print('  ' + f + ': ' + '; '.join(i for i in r.get('issues', []) if i.startswith('Invalid')) + r.get('error', ''))
for k in sorted(tot):
    print(f'{k}: {tot[k]} Pokémon, {bad[k]} inválidos')
print(f'TOTAL: {sum(tot.values())} Pokémon, {sum(bad.values())} inválidos para PKHeX')
for w, n in why.most_common(25):
    print(f'   {n:5d}  {w}')
def total(name, keys):
    path = os.path.join(sys.argv[2], name)
    if not os.path.exists(path):
        return
    d = json.load(open(path))
    t = collections.Counter()
    for v in d.values():
        for k in keys:
            t[k] += v.get(k, 0)
    print(name + ': ' + ', '.join(f'{k}={t[k]}' for k in keys))

# Recuentos del corpus: arreglados / alternativas (bloqueados con opciones) / imposibles.
total('summary.json', ['cases', 'fixed', 'blocked', 'withAlternatives', 'alreadyLegal'])
total('summary_sets.json', ['sets', 'built', 'alternative', 'impossible', 'notInGame', 'noEncounter', 'other'])
sys.exit(1 if sum(bad.values()) else 0)
PY
