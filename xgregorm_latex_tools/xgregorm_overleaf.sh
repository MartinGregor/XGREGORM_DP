#!/usr/bin/env bash
# xgregorm: nahra priecinok LaTeX projektu do lokalneho Overleafu ako novy projekt a prelozi ho.
# Pouzitie:
#   OL_EMAIL=moj@mail OL_PASS=heslo bash xgregorm_latex_tools/xgregorm_overleaf.sh xgregorm_latex "Diplomova praca v5"
# Heslo sa nikam neuklada, cookies sa po behu zmazu. Vysledne PDF: /tmp/xgregorm_overleaf_output.pdf
set -euo pipefail
DIR=${1:?priecinok projektu (s main.tex)}
NAME=${2:-"Diplomova praca"}
B=${OL_URL:-http://localhost:8080}
: "${OL_EMAIL:?nastav OL_EMAIL}" "${OL_PASS:?nastav OL_PASS}"
T=$(mktemp -d); J=$T/cj.txt; trap 'rm -rf "$T"' EXIT

python3 - "$DIR" "$T/upload.zip" <<'E'
import zipfile, os, sys
src, out = sys.argv[1], sys.argv[2]
skip = ('.aux', '.log', '.out', '.toc', '.bbl', '.blg', '.fls', '.fdb_latexmk', '.synctex.gz')
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED) as z:
    for r, d, fs in os.walk(src):
        for f in fs:
            if f.endswith(skip) or f == 'main.pdf':
                continue
            p = os.path.join(r, f)
            z.write(p, os.path.relpath(p, src))
E

csrf=$(curl -s -c $J -b $J $B/login | grep -oP 'name="ol-csrfToken" content="\K[^"]+')
curl -s -o /dev/null -c $J -b $J -H 'Content-Type: application/json' -H "X-Csrf-Token: $csrf" \
  -d "{\"email\":\"$OL_EMAIL\",\"password\":\"$OL_PASS\",\"_csrf\":\"$csrf\"}" $B/login
csrf=$(curl -s -c $J -b $J $B/project | grep -oP 'name="ol-csrfToken" content="\K[^"]+')
resp=$(curl -s -c $J -b $J -H "X-Csrf-Token: $csrf" -F "name=$NAME" \
  -F "qqfile=@$T/upload.zip;type=application/zip" "$B/project/new/upload")
echo "upload: $resp"
P=$(python3 -c "import json,sys;print(json.loads(sys.argv[1])['project_id'])" "$resp")

csrf=$(curl -s -c $J -b $J $B/project/$P | grep -oP 'name="ol-csrfToken" content="\K[^"]+')
curl -s -m 900 -c $J -b $J -H 'Content-Type: application/json' -H "X-Csrf-Token: $csrf" \
  -d '{"draft":false,"check":"silent","incrementalCompilesEnabled":true,"stopOnFirstError":false}' \
  $B/project/$P/compile > $T/compile.json
python3 -c "import json;print('compile status:',json.load(open('$T/compile.json')).get('status'))"
u=$(python3 -c "import json;r=json.load(open('$T/compile.json'));print(next((f['url'] for f in r.get('outputFiles',[]) if f['path']=='output.pdf'),''))")
[ -n "$u" ] && curl -s -b $J -o /tmp/xgregorm_overleaf_output.pdf "$B$u" && echo "PDF: /tmp/xgregorm_overleaf_output.pdf"
echo "projekt: $B/project/$P"
