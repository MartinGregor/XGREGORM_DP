#!/usr/bin/env bash
# xgregorm: subory na odovzdanie do AIS podla pokynov FIIT (C1 text, C2 prilohy, C3 digitalna cast).
# Pouzitie (v ns-3-dev, po preklade xgregorm_compile.sh): bash xgregorm_latex_tools/xgregorm_ais_files.sh [priecinok]
# Vystup: DP_MartinGregor.pdf (po zoznam literatury), DP_prilohy_MartinGregor.pdf, DP_MartinGregor.zip
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
MENO=MartinGregor
OUT=$(realpath -m "${1:-$HOME/xgregorm_AIS}"); mkdir -p "$OUT"
PDF=xgregorm_latex/main.pdf; LOG=xgregorm_latex/main.log
[ -f "$PDF" ] && [ -f "$LOG" ] || { echo "chyba main.pdf/main.log: najprv xgregorm_compile.sh"; exit 1; }
S=$(grep -o 'XGREGORM-PRILOHY-ZACIATOK=[0-9]*' "$LOG" | tail -1 | cut -d= -f2)
N=$(pdfinfo "$PDF" | awk '/^Pages:/{print $2}')
[ -n "$S" ] && [ "$S" -gt 1 ] && [ "$S" -le "$N" ] || { echo "chyba: zaciatok priloh nie je v logu"; exit 1; }
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
pdfseparate "$PDF" "$T/p-%04d.pdf"
pdfunite $(ls "$T"/p-*.pdf | head -n $((S-1))) "$OUT/DP_$MENO.pdf"
pdfunite $(ls "$T"/p-*.pdf | tail -n +$S) "$OUT/DP_prilohy_$MENO.pdf"
bash xgregorm_latex_tools/xgregorm_digital_part.sh "$OUT/DP_$MENO.zip"
echo "text: strany 1-$((S-1)), prilohy: $S-$N z $N"; ls -lh "$OUT"
