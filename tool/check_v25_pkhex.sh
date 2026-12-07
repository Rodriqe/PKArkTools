#!/usr/bin/env bash
# Comprueba con PKHeX lo nuevo de la 2.5: las evoluciones por intercambio (todas
# las posibles en cada juego principal de Gen 1–9, con el Pokémon del dueño del
# save y con el de otro entrenador) y las transferencias en lote entre saves de
# ejemplo (todas las rutas reales de Gen 1 a Gen 9, moviendo y copiando). Los
# Pokémon se generan con la Living Dex (legales), se procesan dentro de saves y se
# releen del save resultante; cada uno pasa por `LegalityAnalysis`.
#
#   tool/check_v25_pkhex.sh            # resumen
#   tool/check_v25_pkhex.sh --detail   # además cada Pokémon inválido
#
# Requiere .NET SDK 10 y PKHeX en .ref/PKHeX (ver tools/pkhex_oracle/README.md).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export NUGET_PACKAGES="$ROOT/.ref/nuget" DOTNET_CLI_HOME="$ROOT/.scratch/dotnet-home"
export DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1 TMPDIR="$ROOT/.scratch/tmp"
export PUB_CACHE="${PUB_CACHE:-$ROOT/.pub-cache}"
OUT="$ROOT/.scratch/v25_oracle"
rm -rf "$OUT" && mkdir -p "$OUT/pk" "$TMPDIR"
dotnet build "$ROOT/tools/pkhex_oracle" -c Release -o "$ROOT/.scratch/oracle-bin" -v quiet -nologo >/dev/null
(cd "$ROOT/packages/pkcore" && V25_ORACLE_OUT="$OUT/pk" dart test test/v25_oracle_test.dart >/dev/null)
dotnet "$ROOT/.scratch/oracle-bin/PkhexOracle.dll" legal "$OUT/pk" "$OUT/legal.jsonl"
python3 - "$OUT/legal.jsonl" "$OUT/pk/summary.json" "${1:-}" <<'PY'
import collections, json, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
summary = json.load(open(sys.argv[2]))
detail = sys.argv[3] == '--detail'
kinds = {'evsrc': 'origen de evolución', 'ev': 'evolución por intercambio', 'bt': 'transferencia en lote'}
tot = collections.Counter(); bad = collections.Counter(); per = collections.Counter(); perbad = collections.Counter()
for r in rows:
    f = r['file']
    kind = f.split('_')[0]
    if kind not in kinds:
        continue
    key = kind + ':' + f.split('_')[1] + ('>' + f.split('_')[2] if kind == 'bt' else '')
    tot[kind] += 1; per[key] += 1
    if not r['valid']:
        bad[kind] += 1; perbad[key] += 1
        if detail:
            print('  ' + f + ': ' + '; '.join(i for i in r.get('issues', []) if i.startswith('Invalid')) + r.get('error', ''))
for k in sorted(per):
    print(f'{k}: {per[k]} Pokémon, {perbad[k]} inválidos')
for kind, label in kinds.items():
    print(f'{label}: {tot[kind]} Pokémon, {bad[kind]} inválidos para PKHeX')
refused = sum(s['skips'].get('illegal', 0) for s in summary)
ready = sum(s['ready'] for s in summary)
print(f'lotes: {len(summary)} (ruta × mover/copiar), {ready} Pokémon listos, {refused} rechazados por ilegales por pkcore')
sys.exit(1 if bad['ev'] or bad['bt'] else 0)
PY
