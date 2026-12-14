# Úloha pre výkonnejší počítač (2026-12-14)

Na slabšom počítači nestačí výkon na Docker (Overleaf) a behy naraz, preto behy pustí výkonnejší počítač a výsledky pushne
do `dp/main`. Pravidlá sú v `CLAUDE.md`: pred commitom sa opýtať, `build/` nemazať a na `origin` nič neposielať.

## Čo je nové v tomto commite

- **Meranie „PRR bez skúšok“** (`xgregorm-stats.h`, `trafficManagerClient80211p.cc`, `trafficManagerServer80211p.cc`, zálohy
  v `xgregorm_kod_zaloha/pred_np_2026-12-14/`). Pri CAM poslanej ako skúška (oboma priamymi technológiami) sa za doručenú
  považuje len kópia hlavnou technológiou. Nový výpis je `XGREGORM-V2VNP,EXP:..,RX:..` hneď za `XGREGORM-V2V`. Ide len
  o meranie a správanie sa nemení.
- **Kód zatiaľ nie je skompilovaný ani overený.** Kompilácia na slabom počítači zamrzla.
- **Text práce v LaTeXe** je v `xgregorm_latex/` (verzia v4, na nahratie do Overleafu). Analýza a praktická časť sú
  zladené a pribudol zoznam skratiek.

## Postup

1. `git pull --ff-only dp main`
2. `./ns3 build` (prekompiluje sa modul automotive).
3. Overenie, že sa správanie nezmenilo (bit po bite rovnako ako referencia):
   ```bash
   python3 xgregorm_gen_scenario.py --vehicles 30 --sim-time 20 --run hybrid --name OVER > /tmp/over.log 2>&1
   grep -E '^XGREGORM-V2V|^XGREGORM-WIFIFRAMES' /tmp/over.log
   rm -rf src/automotive/examples/xgregorm_OVER xgregorm_tmp_OVER
   ```
   Výsledok musí byť `XGREGORM-V2V,EXP:2129,RX:2129` a `XGREGORM-WIFIFRAMES,N:2966,BYTES:323086`. Bez skúšok
   musí platiť aj `XGREGORM-V2VNP,EXP:2129,RX:2129`. Ak sa niečo líši, **série nespúšťať** a napísať to.
4. Spustenie dvoch sérií (každá spustí 3 behy naraz, pri viac RAM sa dá zvýšiť `jobs` v JSON):
   ```bash
   xgregorm_logs/xgregorm_start.sh xgregorm_logs/qft.json
   xgregorm_logs/xgregorm_start.sh xgregorm_logs/qftz.json
   ```
   Ak `systemd-run --user` nefunguje, postup je v Denníku 2026-12-02.

## Čo série merajú (spolu 40 behov po 120 s, 140 áut, rovnaký základ ako `final1`, `qf` a `qt`)

- **`qft`, mesto bez zón, seedy 201-205:**
  - `QFT` = Q + `--q-fast 1` + `--cpm-q 1`, teda odporúčaná kombinácia, ktorá zatiaľ nebola spustená spolu.
  - `QNP` = Q s rovnakými voľbami ako `idea1`/`final1`. PRR musí vyjsť bit po bite ako Q z `idea1` a navyše dá PRR bez skúšok.
- **`qftz`, zóny A, C, D, seedy 1-5:**
  - `AQFT`, `CQFT`, `DQFT` = kombinácia v zónach.
  - `AQNP`, `CQNP`, `DQNP` = Q z `final1`, znova kvôli výpisu `V2VNP`.

## Vyhodnotenie (urobí Claude po pushnutí výsledkov)

- QFT − Q, QFT − QF (`qf`), QFT − QT (`qt`, `qtz`), QFT − MIX: PRR, CPM, uplink, SPATEM (`xgregorm_pair.py`).
- PRR bez skúšok oproti PRR pri Q: o koľko skúšky nadsadzujú PRR (v texte je zatiaľ len odhad, najviac 0,8 bodu).
- Do Denníka v `CLAUDE.md` zapísať výsledky a že behy bežali na výkonnejšom počítači.

Pushnúť stačí logy `xgregorm_logs/qft/` a `xgregorm_logs/qftz/` (a prípadné opravy kódu).
