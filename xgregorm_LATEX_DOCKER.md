# Text práce v LaTeXe a lokálny Overleaf v Dockeri

## Čo je kde

| priečinok | obsah |
|---|---|
| `xgregorm_latex/` | **aktuálny text práce** (šablóna FIIT, analýza + praktická časť, `main.tex`). Tu sa ďalej píše. |
| `xgregorm_latex_archiv/` | staršie verzie, len na porovnanie: `v1_overleaf` (pôvodný projekt analýzy z Overleafu), `proj_v1` (prvý spojený), `proj_v2` (bez opakovaní), `proj_v3` (skontrolované zdroje, Crossref). v4 = `xgregorm_latex/` v commite `3ccfc8c3`. |
| `xgregorm_latex_tools/xgregorm_overleaf.sh` | nahrá priečinok do lokálneho Overleafu ako nový projekt a preloží ho |
| `xgregorm_latex_tools/bibaudit.py` | kontrola zdrojov cez Crossref (spúšťa sa v priečinku projektu), výsledok poslednej kontroly `bibaudit.txt` |
| `xgregorm_diplomova_praca.md`, `xgregorm_literatura.bib` | text práce v Markdowne (zdroj praktickej časti) |

Šablóna: `biblatex` s `backend=bibtex`, štýl `iso-numeric`; každý zdroj vlastným `\cite{}`; zoznam
skratiek `content/skratky.tex`; praktická časť `content/prakticka/00..09.tex`, jej zdroje `bib/prakticka.bib`,
analýza `content/1_..8_*.tex`, jej zdroje `bib/refs.bib` a `appendices/*.bib`.

## Overleaf na tomto počítači (nainštalované 2026-12-28, bez Toolkitu)

Integrácia WSL v Docker Desktop tu nie je zapnutá, preto Overleaf beží ako tri samostatné kontajnery cez `docker.exe`
(Toolkit by potreboval príkaz `docker` vo WSL a priečinky z WSL ako zväzky):
`sharelatex` (obraz `sharelatex/sharelatex:6.1.2-with-texlive` = 6.1.2 + doinštalované kolekcie TeX Live 2025 ako vyššie),
`olmongo` (**MongoDB 8.0** – Overleaf 6.1.2 so 6.0 odmietne štart, replica set `overleaf`), `olredis` (6.2); sieť `olnet`,
dáta v zväzkoch Dockeru `ol_data`, `ol_mongo`, `ol_redis`.

```bash
bash xgregorm_latex_tools/xgregorm_overleaf_docker.sh up      # spustiť (Docker Desktop musí bežať), potom http://localhost:8080
bash xgregorm_latex_tools/xgregorm_overleaf_docker.sh stop    # zastaviť
```

Účet správcu a heslo: `~/overleaf/xgregorm_overleaf_prihlasenie.txt` (mimo gitu). Projekt „Diplomova praca v5“ je nahratý
a v Overleafe sa preloží bez chýb (175 strán). Zmeny urobené v Overleafe sa do `xgregorm_latex/` nedostanú samé:
Menu → Download → Source (ZIP) a rozbaliť do `xgregorm_latex/`.
Zapnuté zdieľanie odkazom (`OVERLEAF_ALLOW_ANONYMOUS_READ_AND_WRITE_SHARING`): projekt sa otvorí bez prihlásenia
odkazom zo súboru s prihlasovacími údajmi (Share → Link sharing).

## Inštalácia Overleafu (Overleaf Toolkit, Community Edition 6.1.2)

Predpoklad: Docker Desktop vo Windows s integráciou WSL (Settings → Resources → WSL integration → Ubuntu),
alebo Docker Engine priamo v Ubuntu. Používateľ v skupine `docker` (inak príkazy cez `sg docker -c "..."`).

```bash
mkdir -p ~/overleaf && cd ~/overleaf
git clone https://github.com/overleaf/toolkit.git overleaf-toolkit
cd overleaf-toolkit
bin/init
sed -i 's/^OVERLEAF_PORT=80$/OVERLEAF_PORT=8080/' config/overleaf.rc   # port 8080, počúva len na 127.0.0.1
echo 6.1.2 > config/version
bin/doctor            # kontrola
bin/up -d             # prvé spustenie stiahne obrazy (~2 GB)
```

Prvý používateľ (admin): v prehliadači `http://localhost:8080/launchpad`, zadať e-mail a heslo, potom
prihlásenie na `http://localhost:8080/login`. Potvrdenie e-mailu netreba (`EMAIL_CONFIRMATION_DISABLED=true`
v `config/variables.env`, ak tam nie je, doplniť a `bin/up -d`).

### Doinštalovanie balíkov TeX Live (nutné, inak šablóna nepreloží)

Obraz Community Edition má len základný TeX Live (chýba slovenčina, biblatex štýly a ďalšie). Raz doinštalovať
a uložiť ako vlastný obraz, aby to prežilo `bin/up`/reštart:

```bash
cd ~/overleaf/overleaf-toolkit
docker exec sharelatex sh -c 'tlmgr option repository https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/tlnet-final && \
  tlmgr install collection-langczechslovak collection-latexextra collection-latexrecommended \
  collection-bibtexextra collection-fontsrecommended collection-pictures collection-mathscience'
docker commit sharelatex sharelatex/sharelatex:6.1.2-with-texlive
echo 6.1.2-with-texlive > config/version
bin/up -d
```

(Repozitár `tlnet-final` = zmrazený TeX Live 2025, ktorý je v obraze 6.1.2; s aktuálnym repozitárom tlmgr odmietne.
Ak obraz obsahuje iný ročník, zistiť ho `docker exec sharelatex ls /usr/local/texlive/` a zmeniť rok v adrese.)

### Bežná práca

```bash
cd ~/overleaf/overleaf-toolkit
bin/up -d          # spustiť (Docker Desktop musí bežať)
bin/stop           # zastaviť – uvoľní RAM, keď bežia simulácie
bin/logs -f web    # pri problémoch
```

Projekty a používatelia sú v `~/overleaf/overleaf-toolkit/data/` (mongo, redis, overleaf) – pri presune na iný
počítač stačí skopírovať celý priečinok `overleaf-toolkit` (pri zastavenom Overleafe) a obraz
`docker save sharelatex/sharelatex:6.1.2-with-texlive | gzip > ol.tar.gz` / `docker load < ol.tar.gz`.

## Nahratie a preklad textu práce

Cez webové rozhranie: z `xgregorm_latex/` urobiť ZIP (obsah priečinka, nie priečinok sám) → New Project →
Upload Project. Alebo skriptom (vytvorí nový projekt, preloží, stiahne PDF):

```bash
cd ~/VaN3Twin/ns-3-dev
OL_EMAIL='tvoj@mail' OL_PASS='tvoje_heslo' bash xgregorm_latex_tools/xgregorm_overleaf.sh xgregorm_latex "Diplomova praca v5"
```

Rýchla kontrola prekladu bez webového rozhrania (preklad priamo v kontajneri):

```bash
docker exec sharelatex rm -rf /tmp/proj && docker cp xgregorm_latex sharelatex:/tmp/proj
docker exec -w /tmp/proj sharelatex sh -c 'latexmk -pdf -interaction=nonstopmode -f main.tex >latexmk.out 2>&1; \
  pdfinfo main.pdf | grep Pages; grep -nE "^! " main.log | head; \
  grep -E "Citation .* undefined|Reference .* undefined" main.log | sed -E "s/ on page.*//" | sort -u'
docker cp sharelatex:/tmp/proj/main.pdf /tmp/main.pdf
```

Výstup má byť bez riadkov `! ...` a bez nedefinovaných citácií/odkazov (v3: 149 strán).

**Úpravy z Overleafu späť do gitu:** Overleaf CE nemá git bridge, preto po úpravách v prehliadači projekt
stiahnuť (Menu → Download → Source), rozbaliť do `xgregorm_latex/` a commitnúť. Nepísať súčasne v Overleafe
aj v `xgregorm_latex/` na disku.

## Preklad bez Overleafu (TeX Live v Dockeri)

`bash xgregorm_latex_tools/xgregorm_compile.sh xgregorm_latex` – preloží projekt v obraze `texlive/texlive:latest`
(plný TeX Live 2026, ~5 GB, raz `docker pull texlive/texlive:latest`) a uloží `xgregorm_latex/main.pdf` a `main.log`.
Funguje aj bez integrácie WSL v Docker Desktop (volá `docker.exe` s vlastným `DOCKER_CONFIG`, inak chyba
`docker-credential-desktop`). Vypíše chyby `! ...` a nedefinované citácie/odkazy.

Digitálna časť na odovzdanie do AIS: `bash xgregorm_latex_tools/xgregorm_digital_part.sh` → `~/xgregorm_DP_digitalna_cast.zip`
(PDF, anotácie, zdroje LaTeXu, `git archive HEAD` repozitára; obsah opisuje príloha E dokumentu).

## Stav (2026-12-28)

- v3 preložená v Overleafe bez chýb (149 strán).
- **v5 (2026-12-28) preložená v TeX Live 2026 bez chýb a bez nedefinovaných odkazov, 175 strán**: doplnené náležitosti
  podľa vzoru FIIT (titulný list, miesto na zadanie `assets/PDFs/zadanie.pdf`, čestné prehlásenie, poďakovanie,
  anotácie SK/EN 150–200 slov, ciele a štruktúra v úvode, zhodnotenie s tým, čo je vlastné a čo prevzaté, prílohy
  A plán práce a vyhodnotenie, B technická dokumentácia, C politiky, D parametre, E obsah elektronického média).
- **Pred odovzdaním doplniť ručne:** PDF zadania z AIS, evidenčné číslo (`\myEvidenceNumber`), skontrolovať názov,
  program/odbor, typ práce a mesiac odovzdania v `preamble/preamble.tex`, podpísať čestné prehlásenie.
