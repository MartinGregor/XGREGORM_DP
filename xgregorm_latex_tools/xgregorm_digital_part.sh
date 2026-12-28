#!/usr/bin/env bash
# xgregorm: zbali digitalnu cast prace na odovzdanie do AIS (priloha "Obsah elektronickeho media").
# Pouzitie (v ns-3-dev, po preklade dokumentu): bash xgregorm_latex_tools/xgregorm_digital_part.sh [vystup.zip]
# Obsah: diplomova_praca.pdf, anotacie (txt), latex/ (zdroje dokumentu), ns-3-dev/ (git archive HEAD = commitnuty stav).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
OUT=$(realpath -m "${1:-$HOME/xgregorm_DP_digitalna_cast.zip}")
[ -f xgregorm_latex/main.pdf ] || { echo "chyba main.pdf: najprv bash xgregorm_latex_tools/xgregorm_compile.sh"; exit 1; }
git diff --quiet HEAD || echo "POZOR: necommitnute zmeny sa do ns-3-dev/ nedostanu (git archive HEAD)"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/d/latex" "$T/d/ns-3-dev"
cp xgregorm_latex/main.pdf "$T/d/diplomova_praca.pdf"
sed 's/\\%/%/g' xgregorm_latex/preamble/anotacia_sk.tex > "$T/d/anotacia_sk.txt"
sed 's/\\%/%/g' xgregorm_latex/preamble/anotacia_en.tex > "$T/d/anotacia_en.txt"
git archive HEAD xgregorm_latex | tar -x -C "$T" && cp -r "$T/xgregorm_latex/." "$T/d/latex/"
git archive HEAD | tar -x -C "$T/d/ns-3-dev"
rm -f "$OUT"; python3 -c "import shutil,sys; shutil.make_archive(sys.argv[1][:-4], \"zip\", sys.argv[2])" "$OUT" "$T/d"
ls -lh "$OUT"; echo "AIS limit 1 GB; vacsi archiv odovzdat veducemu ako datovu sadu."
