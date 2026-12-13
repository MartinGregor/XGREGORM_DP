# XGREGORM_DP – diplomová práca (Martin Gregor)

**Téma:** výber rádiového prístupového systému (RAT) vo vozidlovej sieti – hybrid 802.11p (ITS-G5) + NR-V2X
sidelink + LTE. Vlastná metóda **Q** vyberá priamu technológiu podľa nameranej spoľahlivosti doručenia CAM
od susedov (poradové číslo v poli Reserved hlavičky GeoNetworking), s rozšíreniami QF (rýchla reakcia),
CPM-Q (CPM podľa kvality) a PX (mapa kvality použitá len pri súhlase s meraním).

Simulátor: **VaN3Twin** (ns-3 + SUMO, snapshot `0e70bb36`), 5G-LENA NR-v2.2, SUMO 1.18.0; kontrola
v **OMNeT++ 6.0.3 + Veins 5.2**. Pôvodné README autorov VaN3Twin je v `README_VaN3Twin.md`.

## Kde začať

| súbor | čo obsahuje |
|---|---|
| `xgregorm_diplomova_praca.md` | **text diplomovej práce** (~57 normostrán, Markdown, citácie `[@kluc]`) |
| `xgregorm_literatura.bib` | literatúra v BibTeX (54 záznamov; `OVERIT` = treba overiť údaje pred odovzdaním) |
| `CLAUDE.md` | pravidlá projektu, **zoznam všetkých zmien v kóde autorov**, interpretácia metrík a **Denník** – všetky behy, tabuľky a závery chronologicky |
| `xgregorm_STAV_PRACE.md` | stav práce, kde sa čo zastavilo, časy behov, prehľad od prvého spustenia |
| `xgregorm_PLAN_PREDIKCIA.md` | plán experimentov: hypotézy H1–H5, politiky, scenáre, kritériá úspechu, definície sérií (časť 9) |
| `xgregorm_PRENOS_NA_NOVY_PC.md` | ako projekt rozbehnúť na novom počítači (archívy v GitHub Release `prenos-2026-11-02`) |
| `xgregorm_prezentacia/` | prezentácia (`.pptx`), jednoduché vysvetlenie práce (`.docx`), zdroje a skripty na ich generovanie |

## Čo je čie

- **Kód autorov VaN3Twin:** `src/` (moduly `automotive`, `traci`, `nr`, `cv2x`, …), mapy a príklady autorov.
  Moje zásahy do neho sú označené komentárom `xgregorm` a vypísané v tabuľke „Moje zmeny“ v `CLAUDE.md`.
- **Všetko moje má prefix `xgregorm`.**
- `src/lte/`, `src/buildings/`, `src/spectrum/` sú v `.gitignore` (z ns-3); moje zmeny v nich sú v repozitári
  ako záloha / diff v `xgregorm_kod_zaloha/`.

## Môj kód (C++)

| súbor | účel |
|---|---|
| `src/automotive/examples/xgregorm-hybrid.cc` | hybridný scenár 802.11p + LTE + NR-V2X: kanály (aj mestský 3GPP s budovami), výpadky technológií, záťaž pozadia (SPATEM/MAPEM, CPM), podpis, DCC, koexistencia v 5.9 GHz, zmes výbavy, telefóny, chodci, kancelárie s Wi-Fi 6E, zóny, orákulá, 1000 áut |
| `src/automotive/model/Applications/xgregorm-hybrid-socket.h` | prepínač ciest pod GeoNetworking (socket posiela cez 802.11p / LTE / NR), DCC fronta, značka poradového čísla |
| `src/automotive/model/Applications/xgregorm-qos-core.h` | **jadro metódy Q** bez závislosti od simulátora (záznam CAM, chýbajúce poradové čísla, EMA, rozhodnutie, QF, PX, relatívne oneskorenie) – používa ho ns-3 aj OMNeT++ |
| `src/automotive/model/Applications/xgregorm-stats.h` | merania: skutočné PRR auto-auto, uplink, vek informácie, záťaž (CBR, SL-CBR, PRB), PRR po autách, informácia v križovatke, mapa kvality |
| `src/automotive/model/Applications/xgregorm-gbm.h` | naučené stromy (GBM) v aute (alternatíva GS) |
| `trafficManagerClient80211p.cc/.h` (autorov, rozšírené) | rozhodovanie v aute: Q, QF, CPM-Q, PM, PX, bandit, GS, metódy z literatúry KH (Khalid 2024), LD (Mir 2015), DICART (Karoui 2022) |
| ďalšie opravy autorov | desynchronizácia CAM, lokálne riadenie semaforov, NaN v trafficManager, únik pamäte v GeoNet, 5G-LENA (> 255 UE, bearer, „Cannot TX while RX“, „Unknown IP type“), LTE RRC/X2 – podrobne `CLAUDE.md` |

## Skripty (Python, spúšťať z `ns-3-dev`)

| skript | účel |
|---|---|
| `xgregorm_gen_scenario.py` | generátor scenárov (mapa `xgregorm_mesto`, `city-center`, budovy, RSU), spúšťač simulácie a súhrn metrík; príklady v `CLAUDE.md`, časť „Ako sa pracuje“ |
| `xgregorm_import_scenario.py` | import publikovaných scenárov SUMO (Bologna Acosta, Pasubio) do `xgregorm_scenare/` |
| `xgregorm_eval.py` | tabuľka metrík z logov behov, párové porovnanie politík, Holm |
| `xgregorm_pair.py` | všeobecné párové porovnanie dvoch konfigurácií na spoločných seedoch (95 % interval) |
| `xgregorm_final_eval.py` | záverečné porovnanie `final1` + `final2` (seedy 1–10) |
| `xgregorm_idea_eval.py` | vyhodnotenie nápadov 1–6 (`idea1`, `idea26`) |
| `xgregorm_lit_eval.py` | porovnanie s metódami z literatúry (`lit`, `lit3`) |
| `xgregorm_gap_eval.py` | podiel dosiahnuteľného zisku voči orákulu O3 / O0 (bootstrap) |
| `xgregorm_car_eval.py` | PRR po autách (spravodlivosť) a čerstvosť informácie v križovatke |
| `xgregorm_clk_eval.py` | citlivosť na chybu hodín (`clk`, `clk2`) |
| `xgregorm_scal_eval.py` | overenie zjednodušení pre 1000 áut na 140 autách |
| `xgregorm_ratcmp_eval.py` | ns-3 vs. OMNeT++ (poradie politík) |
| `xgregorm_algo_select.py`, `xgregorm_pred_train.py`, `xgregorm_gbm_export.py`, `xgregorm_pred_model.txt` | výber a učenie predikčných modelov (GBM, MLP, GRU, Kalman, logit) na záznamoch `--feat-log` |

## Scenáre

| priečinok | čo |
|---|---|
| `src/automotive/examples/xgregorm_mesto/` | malá mriežka 3 × 3 s obchvatom (začiatky práce) |
| `src/automotive/examples/xgregorm_city_center/` | city-center, 9 semaforov, 3 pruhy, budovy – **hlavný scenár vyhodnotenia** (140 áut) |
| `xgregorm_scenare/acosta/`, `xgregorm_scenare/pasubio/` | publikované scenáre Bologna (iTETRIS, Bieker a kol. 2015), 883 a 704 áut |

## Výsledky – `xgregorm_logs/`

Každá séria má definíciu `<séria>.json` (konfigurácie a seedy), priečinok s logmi behov a súbor
`*_eval.txt` s vyhodnotením. Spúšťač: `xgregorm_series.py` + `xgregorm_start.sh` (po prerušení preskočí hotové
behy, `*Done` = séria dokončená). Seedy: ladenie 101–103, vyhodnotenie 1–10 (zóny) a 201–205 (bez zón).

| séria | čo sa overovalo | kapitola práce |
|---|---|---|
| `C6*.log`, `LA/LE/LP/RA.log`, `kal.sh` | kalibrácia (rýchlosť 802.11p, poloha a šírka NR) | 7.1 |
| `dev` … `dev7` | ladiace série (seedy 101–103): kvalita, mapa, zóny, orákulá, stromy, bandit | 6, 7.1, 7.3 (H2) |
| `final1`, `final2` | **hlavné porovnanie** Q, PM, GS, MIX, orákulá O0/O3, zóny A/C/D/T, seedy 1–10 | 7.3 |
| `idea1`, `idea26` (+ `idea2`–`idea6.json`) | referencie FW/FN/MIX/ALL/Q a nápady I1–I6, seedy 201–205 | 7.2, 7.11 |
| `lit` (`lit`, `lit2`, `lit3`) | metódy z literatúry KH, LD, DICART (DC, férový DCX) | 7.8 |
| `env`, `envx` | realistické okolie (telefóny, chodci, kancelárie, Wi-Fi 6E) | 7.8 |
| `px`, `px2` | vylepšená predikcia PX, seedy 1–10 | 7.4 |
| `qf` | rýchla reakcia QF | 7.4 |
| `qt`, `qtz` | CPM podľa kvality (QT), DCC offload, bez zón a v zónach | 7.4, 7.8 |
| `sens` | citlivosť parametrov Q (margin, skúšky, limit oneskorenia) | 7.6 |
| `clk` (`clk`, `clk2`) | chyba hodín, relatívne oneskorenie | 7.6 |
| `dens` | hustota premávky 70 / 140 / 280 áut | 7.7 |
| `ext`, `extz` | PRR po autách, informácia v križovatke | 7.5 |
| `ratcmp` | ns-3 vs. OMNeT++ (OMNeT++ behy v `xgregorm_omnet/run_RAT_C_s*`) | 7.10 |
| `scal140`, `big1000`, `K1000_*` | zjednodušenia pre veľké scenáre a 1000 áut | 7.7 |
| `acosta`, `acosta_env`, `pasubio`, `pasubio_env` | publikované scenáre Bologna, s okolím aj bez neho | 7.9 |
| `gap_eval*.txt` | podiel dosiahnuteľného zisku | 7.3, 7.4 |
| `mem*.log`, `claude_pamat/`, `prostredie_stary_pc.md`, `apt_balicky.txt` | pamäť behov, záloha poznámok, popis prostredia | – |

Podrobné čísla každej série sú v Denníku v `CLAUDE.md` pod dátumom vyhodnotenia.

## OMNeT++ – `xgregorm_omnet/`

Ten istý scenár SUMO v OMNeT++ 6.0.3 + Veins 5.2 (len 802.11p; druhá technológia ako druhé 802.11p na
samostatnom kanáli), mestský kanál TR 37.885 (`XgV2vUrban`), aplikácia `XgCamApp` so spoločným jadrom
`xgregorm-qos-core.h`. Postup a tabuľky: `xgregorm_omnet/README.md`, logy porovnaní: `xgregorm_omnet/vysledky/`.

## Rýchly štart

```bash
cd ~/VaN3Twin/ns-3-dev
./ns3 build                                              # len po zmene C++
python3 xgregorm_gen_scenario.py --map city-center --vehicles 140 --run hybrid --channel urban ...   # celé voľby v xgregorm_logs/final1.json
python3 xgregorm_pair.py "Q=xgregorm_logs/final1/CQ" "MIX=xgregorm_logs/final1/CMIX" 1-5
```

Referenčný beh na overenie inštalácie: 30 áut, 20 s → `XGREGORM-V2V,EXP:2129,RX:2129` (viď `xgregorm_PRENOS_NA_NOVY_PC.md`).
