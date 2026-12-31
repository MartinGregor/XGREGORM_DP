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
# pypdf (zdielane fonty; pdfunite ich kopiruje ku kazdej strane -> 13x vacsie PDF)
PY=$HOME/.local/share/xgregorm_pdfvenv/bin/python
[ -x "$PY" ] || { python3 -m venv "${PY%/bin/python}" && "${PY%/python}/pip" -q install pypdf; }
"$PY" -I -c '
import sys, pypdf
src, s, a, b = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
n = len(pypdf.PdfReader(src).pages)
for out, (x, y) in ((a, (0, s-1)), (b, (s-1, n))):
    w = pypdf.PdfWriter(); w.append(src, pages=(x, y), import_outline=False)
    w.compress_identical_objects(); w.write(out)
' "$PDF" "$S" "$OUT/DP_$MENO.pdf" "$OUT/DP_prilohy_$MENO.pdf"
bash xgregorm_latex_tools/xgregorm_digital_part.sh "$OUT/DP_$MENO.zip"
echo "text: strany 1-$((S-1)), prilohy: $S-$N z $N"; ls -lh "$OUT"
