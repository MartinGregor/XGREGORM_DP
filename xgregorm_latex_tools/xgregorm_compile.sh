#!/usr/bin/env bash
# xgregorm: preklad LaTeX projektu v Docker obraze texlive/texlive (plny TeX Live) bez Overleafu.
# Pouzitie: bash xgregorm_latex_tools/xgregorm_compile.sh [priecinok]   -> PDF priecinok/main.pdf, log priecinok/main.log
# Funguje s docker v WSL aj s docker.exe z Docker Desktop (bez integracie WSL).
set -uo pipefail
# docker.exe bez integracie WSL: vlastny config bez credsStore (inak chyba docker-credential-desktop)
if ! command -v docker >/dev/null; then mkdir -p /mnt/c/Users/$USER/.docker_xg; [ -f /mnt/c/Users/$USER/.docker_xg/config.json ] || echo "{\"auths\":{}}" > /mnt/c/Users/$USER/.docker_xg/config.json; export DOCKER_CONFIG="C:\\Users\\$USER\\.docker_xg" WSLENV=DOCKER_CONFIG; fi
DIR=$(realpath "${1:-xgregorm_latex}")
D=$(command -v docker || echo /mnt/c/Users/$USER/AppData/Local/Programs/DockerDesktop/resources/bin/docker.exe)
SRC=$DIR; [[ $D == *.exe ]] && SRC=$(wslpath -w "$DIR")
C=xgregorm_tex
"$D" rm -f $C >/dev/null 2>&1
"$D" create --name $C -w /proj texlive/texlive:latest sleep infinity >/dev/null
"$D" start $C >/dev/null
"$D" cp "$SRC" $C:/proj0
"$D" exec $C sh -c 'cp -r /proj0/. /proj && cd /proj && rm -f main.aux main.bbl && latexmk -pdf -shell-escape -interaction=nonstopmode -f main.tex >latexmk.out 2>&1; pdfinfo main.pdf 2>/dev/null | grep Pages; echo "--- chyby:"; grep -nE "^! " main.log | head -20; echo "--- nedefinovane:"; grep -E "Citation .* undefined|Reference .* undefined" main.log | sed -E "s/ on page.*//" | sort -u | head -30'
for f in main.pdf main.log latexmk.out; do
  if [[ $D == *.exe ]]; then "$D" cp $C:/proj/$f "$(wslpath -w "$DIR")\\$f" 2>/dev/null; else "$D" cp $C:/proj/$f "$DIR/$f" 2>/dev/null; fi
done
"$D" rm -f $C >/dev/null
