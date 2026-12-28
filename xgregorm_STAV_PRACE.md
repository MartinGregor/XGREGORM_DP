# Stav práce a prenos na iný počítač (xgregorm)

Zapísané 2026-11-02 po zastavení behov. Tento súbor hovorí, **kde sa práca zastavila, ako v nej pokračovať
a čo všetko sa spravilo**. Podrobné tabuľky a závery sú v Denníku v `CLAUDE.md`, pravidlá projektu tiež tam.

## ★ SÚHRN CELEJ PRÁCE (stav 2026-12-28, má prednosť pred všetkým nižšie)

Všetky simulácie sú hotové, nič nebeží. Výsledky sú v Denníku (`CLAUDE.md`), v texte práce
(`xgregorm_diplomova_praca.md`, LaTeX `xgregorm_latex/`) a všetko je na `dp/main`. Sekcie nižšie sú história.

### 1. Čo je cieľom
Auto má tri technológie: **802.11p (ITS-G5)**, **NR-V2X sidelink (PC5)** a **LTE (Uu, cez bunku)**. Práca rieši,
**ktorou technológiou má auto poslať každú správu** (CAM, CPM), aby ju susedia a cestné jednotky (RSU) dostali.
Vlastný algoritmus sa porovnáva s pevným výberom, s náhodným rozdelením 50/50 a s metódami z literatúry.

### 2. Môj algoritmus Q a jeho rozšírenia (ako funguje)
- **Q (výber podľa nameranej kvality):** prepínač pod GeoNet zapíše do nevyužitého bajtu hlavičky GeoNet poradové
  číslo CAM a technológiu. Každé auto z poradových čísel susedov do 100 m počíta, aký podiel ich CAM prišiel načas
  (≤ 100 ms), zvlášť pre 802.11p a NR (okno ~2 s). Raz za sekundu prejde na druhú technológiu, ak je lepšia aspoň
  o 0.05 a nie je zahltená, s pravdepodobnosťou zisk/0.4 (aby neprešli všetci naraz). Skúšky 0.5 Hz = občas kópia
  CAM druhou technológiou, aby sa merala aj tá. Synchronizované hodiny netreba (`--lat-rel`).
  Spustenie: `--clean 1 --init-main 2 --qos-rat 1 --probe-hz 0.5`. Jadro: `xgregorm-qos-core.h`.
- **QT** = Q + `--cpm-q 1`: aj CPM ide technológiou podľa kvality (inak CPM zahltí hlavnú technológiu). Základná podoba.
- **QTR15** = QT + `--q-red 0.15`: kópia CAM aj druhou technológiou, keď je jej kanál vyťažený pod 0.15. Najlepšia konfigurácia na mape 3 × 3 a v Bologni.
- **QFT** = Q + `--q-fast 1 --cpm-q 1`: navyše krátke okno 0.5 s a okamžité prepnutie pri prudkom poklese. Použité pri 500-1000 autách.
- `--q-cov`: kópia, keď sused má len druhú technológiu (zmes výbavy áut).
- Skúšané a horšie/bez prínosu (ostáva v kóde a v práci): mapa kvality (PM), vylepšená predikcia PX (malý zisk len pri stálych zónach),
  naučené stromy (GS), bandit, výber podľa záťaže, DCC offload (v zónach škodí), orákulá ako horná hranica.

### 3. S čím sa porovnáva
- **FW / FN** = len 802.11p / len NR, **MIX** = náhodne 50/50, **MIXP** = 50/50 + rovnaké skúšky ako Q
  (kľúčová referencia: rozdiel voči MIXP je zisk samotného výberu, nie kópií), **ALL** = každá CAM všetkými.
- Literatúra: **KH** Khalid a kol. 2024, **DCX** DICART (Karoui a kol. 2022, férová verzia), **LD** Mir a kol. 2015 (podľa vyťaženia).
- Metriky: **PRR** CAM auto-auto do 100 m (aspoň jedna kópia), **PRR bez skúšok** (`XGREGORM-V2VNP`), CPM, uplink do RSU, SPATEM.
  Párové porovnanie na tých istých seedoch, 95 % interval (`xgregorm_pair.py`).

### 4. Prostredie (ako realisticky)
ns-3 + SUMO (VaN3Twin), mestský kanál 3GPP s budovami, rýchle úniky, podpis ETSI, SPaT/MAPEM, CPM všetkých áut,
DCC (ETSI TS 102 687), limit CR pre NR, telefóny v autách, 802.11p 6 Mbit/s a citlivosť −88 dBm, NR 20 MHz vedľa 802.11p.
Mapy: city-center 3 × 3 (140-280 áut), 5 × 5 (500-1000 áut, 25 RSU, 9 buniek LTE), publikované scenáre Bologna
Acosta (883 áut) a Pasubio (704, špička 981). Kontrolne aj OMNeT++/Veins (rovnaké poradie politík).

### 5. Hlavné výsledky (čo tvrdiť v práci)
**Bez umelých zón výber pomáha vtedy, keď sú kanály vyťažené.** Rozdiel PRR voči MIXP (50/50 s rovnakými skúškami):

| Scenár | Rozdiel PRR | Poznámka |
|---|---|---|
| mapa 3 × 3, 140 áut (QTR15, n = 5) | +0.038 | hlavne vďaka kópii; výber nad rovnakou kópiou +0.014, CPM +0.031 |
| mapa 3 × 3, 210 áut | +0.013 | nepreukázané |
| mapa 3 × 3, **245 áut** | **+0.064** | n = 5, lepšie všetky 4 metriky |
| mapa 3 × 3, **280 áut** | **+0.088** | n = 5, lepšie všetky 4 metriky, bez skúšok +0.102 |
| mapa 5 × 5, 500 áut (QFT) | +0.006 | nepreukázané |
| mapa 5 × 5, **750 áut** | **+0.053** | n = 3, SPATEM −0.016 |
| mapa 5 × 5, **1000 áut** | **+0.051** | len 1 seed, SPATEM −0.033 |
| Bologna Acosta (883) | **+0.041** | n = 3, CPM −0.022 |
| Pasubio v špičke (981) | **+0.041** | n = 3 |
| Pasubio mimo špičky (704) | +0.008 | bez skúšok horšie → tu výber nepomáha |

Ďalej preukázané:
- **S umelými zónami** (lokálne zhoršenie príjmu, kontrolovaný experiment): Q − MIXP +0.046 až +0.095, QF ešte +0.014 až +0.018.
- **Voči literatúre:** Q je výrazne lepšie než KH (+0.15 až +0.30) a DICART (+0.04 až +0.17), lepšie než LD (+0.05).
- **Zmes výbavy:** Q + `--q-cov` +0.117 voči 50/50 (92 % zisku výberu podľa výbavy susedov).
- **Spravodlivosť:** Q zdvihne najhoršie autá (podiel áut s PRR < 0.9: 54 % → 31 %), čerstvejšia informácia v križovatke.
- **Predikcia** pridá najviac ~0.01; horná hranica pozerania dopredu je malá (+0.007 až +0.011).
- **Bez preťaženia** je výber rovnako dobrý ako 50/50 so skúškami (neškodí), samotné Q bez `--cpm-q` má horšie CPM.

### 6. Moje opravy cudzieho kódu (treba spomenúť v práci a nahlásiť)
VaN3Twin: desynchronizácia CAM, NaN slučka v trafficManager, `vdpTraci` pre RSU, únik pamäte v `geonet.cc`.
5G-LENA: pád pri > 255 NR zariadeniach (`nr-ue-mac.cc`, `nr-sl-ue-rrc.cc`), „Unknown IP type“, „Cannot TX while RX“.
ns-3 LTE: pády pri odovzdávaní (`lte-enb-rrc.cc`). Podrobne tabuľka „Moje zmeny“ v `CLAUDE.md`, zálohy `xgregorm_kod_zaloha/`.

### 7. Ako to zopakovať
```bash
cd ~/VaN3Twin/ns-3-dev
./ns3 build                                          # len po zmene C++ (build/ nikdy nemazať)
python3 xgregorm_gen_scenario.py --vehicles 30 --sim-time 20 --run hybrid --name OVER   # kontrola: EXP:2129,RX:2129
MEMHIGH=12G bash xgregorm_logs/xgregorm_chain.sh meno xgregorm_logs/d280.json         # séria zo spec JSON (hotové preskočí)
python3 xgregorm_pair.py "A=xgregorm_logs/d280/N280QTR15" "B=xgregorm_logs/d280/N280MIXP" 201-203   # párový rozdiel (seedy 204-205 sú v d280b)
```
Spec každej série = `xgregorm_logs/<séria>.json` (voľby a seedy), logy = `xgregorm_logs/<séria>/`.
Pamäť: 140 áut ~1-3 GB, 280 áut ~5 GB, Bologna 5-11 GB, 1000 áut ~30 GB (RAM 22 GB + swap 16 GB; `/swapfile_xg`
treba po reštarte WSL zapnúť z Windows: `wsl -u root swapon /swapfile_xg`; `memory.high` aspoň 21.4 GB, inak sa beh zasekne).
Časy: 140 áut / 120 s ~1-1.5 h, 280 áut ~3-4 h, Bologna 2-6 h, 750 áut 5-12 h, 1000 áut 9-17 h.

### 8. Čo ostáva
- Skompilovať LaTeX (na tomto PC nie je), skontrolovať tabuľky 7.13a/b v `07.tex`; abstrakt doplniť aj do LaTeXu.
- Nepovinné: 1000 áut na ďalších seedoch (n = 1), scenáre nehody (`acosta_acc`, `pasubio_acc`) pripravené, nespustené.
- Nápady: spojiť kvalitu, záťaž a výbavu susedov do jedného pravidla; prah kópie podľa záťaže namiesto pevného 0.15;
  DCC offload len s kontrolou kvality cieľovej technológie.

## História: stav 2026-12-20 11:10 (neaktuálne)

**Cieľ (zadanie používateľa 2026-12-15):** realistický, preukázateľný scenár bez umelých zón, kde výber technológie (Q)
jasne pomáha, alebo vylepšiť Q tak, aby bolo výrazne lepšie než 50/50 a ideálne aj než iné spôsoby výberu.
Behy, ktoré len pridávajú autá (500/750/1000), idú na koniec fronty. Výsledky a tabuľky: Denník v `CLAUDE.md` (2026-12-15).

### Čo je už preukázané (seedy 201-205, mesto 140 áut, bez zón)
- **QT (Q + CPM podľa kvality) / QTI1 (+ DCC offload 20 ms)** sú lepšie než 50/50 aj **bez skúšok** a aj voči 50/50
  s rovnakými skúškami: QTI1 − MIXPI1 PRR +0.026 (+0.023, +0.030), bez skúšok +0.030; CPM n. s. Samotné Q bez `--cpm-q`
  tento zisk nemá (+0.004 n. s.) → základnou podobou algoritmu je QT.
- **Zmes výbavy áut** (30 % len 802.11p, 30 % len NR, 40 % oboje; `eq140`): výber podľa výbavy susedov +0.127 PRR voči
  50/50, Q/QFT len +0.022/+0.025 → nekompatibilita je v realistickej flotile hlavný problém.

- **Adaptívna redundancia (`qred`, 5 seedov hotové 2026-12-16 04:00: QTR15 − MIXP PRR +0.038, CPM +0.006, uplink +0.014 – všetko preukázané; QTR15 − ALL PRR n. s., CPM +0.117).** Priebežne (201-203): QTR15 (QT + kópia CAM druhou technológiou, keď je jej
  kanál pod 0.15) − MIXP: PRR **+0.039** (+0.027, +0.051), uplink +0.014, CPM +0.003 (n. s.); QTR15 − QT PRR +0.016,
  CPM +0.002 (n. s.). QR25 − MIXP PRR +0.075, ale CPM −0.055. QD (kópia vždy, bez LTE) − ALL PRR +0.038, CPM +0.028,
  SPATEM +0.099.

- **Výber vs. kópia (`qredmix`, 5 seedov, 2026-12-16 08:30): QTR15 − MIXPR15 (rovnaká kópia, 50/50 bez výberu) PRR +0.014
  (+0.008, +0.020), CPM +0.031 (+0.020, +0.043), uplink +0.008; samotná kópia (MIXPR15 − MIXP) PRR +0.024, CPM −0.026** → výber pridáva zisk aj nad redundanciou. MIXPD ≈ QD (kontrola).
- **Zmes výbavy, 5 seedov: EQQC (Q + `--q-cov`) − EQMIX PRR +0.117, − EQNB −0.010** (92 % zisku výberu podľa výbavy); EQQTC (+ `--cpm-q`) PRR o 0.04 horšie.
- **13:25:** `qred2` priebežne (201-202, n = 2, nič preukázané): QTI1R15 − QTR15 PRR −0.002, CPM +0.020; QTR20 − QTR15 PRR +0.007, CPM −0.009 → zatiaľ ostáva QTR15. `d280` 47. s zo 120 (swapuje, ~17 s simulácie za hodinu), Bologna BMIXP_s1 28. s zo 60. Ďalej: po 5 seedoch `qred2` vyhodnotiť, po `d280` QTR15/QT/QTI1 − MIXP pri 280 autách, potom Bologna QTR15 − MIXP.
- **15:20:** pamäť došla (swap 6.7/8 GB, behy 280 áut ~3 s simulácie za hodinu) → `d280` zastavená (čiastočné logy `d280/prerusene2/`), znova s 1 behom naraz po skončení `qred2` (`xgregorm_after_pid.sh 45568 8G chain_d280b`).
- **2026-12-18 04:35:** `d280` priebežne (201-202, n = 2): **pri 280 autách QT/QTR15/QTI1 − MIXP PRR +0.088 / +0.089 / +0.097, CPM +0.086 / +0.086 / +0.155, SPATEM +0.072 až +0.075** (QTI1 PRR preukázané už pri n = 2, ostatné p ≈ 0.06) → hustá premávka bez zón je najsilnejší realistický scenár. Pasubio seed 1: PQTR15 0.860 / PMIXP 0.851 PRR (bez skúšok 0.800 / 0.813 – overiť na 3 seedoch). Zóny seed 1: AMIXP 0.710 / CMIXP 0.680 oproti AQ 0.788 / CQ 0.790 (skúšky v 50/50 zisk Q nevysvetľujú). Strážca pamäte `guard2` o 02:12 zastavil všetky 3 behy (uviaznutie, SIGSTOP pamäť neuvoľní) → vypnutý, rezervu robí swap 8 GB. Beží: `d280` N280QTI1_s203, Pasubio PMIXP_s2, `mixpz` DMIXP_s1; potom rush → 500/750/1000.
- **Fronta 11:55:** `d280` (2 naraz), `qred2`, Bologna BMIXP/BQTR15 → PMIXP/PQTR15 (1 naraz, `chain_bolo3`), potom `rush` seed 1 (RMIX hotové, RMIXP, RQTR15) cez `xgregorm_after_pid.sh`; na koniec mixpz, 500/750/1000.

### Čo práve beží (RAM je limit, nie CPU; 4 behy ~16 GB)
- `eq140b` (1 beh naraz), potom `d280`; po `qredmix` séria `qred2` (QTI1R15, QTR20; 201-205).
- `qredmix` (nové 2026-12-16) – MIXPR15 = MIXP + `--q-red 0.15`, MIXPD = MIXP + `--q-red 1`, seedy 201-205. Účel:
  oddeliť zisk výberu od zisku redundancie (QTR15 − MIXPR15, QD − MIXPD). C++: `--q-red` meria záťaž aj bez pravidla
  kvality (predtým by pri 50/50 kopírovalo vždy), `OVER` bit po bite.
- `rush` – špička na Pasubiu (RMIX ~9.6 GB), jobs 1.
- Čakajú: `d280` (jobs 2) po skončení procesu `eq140b` (`xgregorm_after_pid.sh`, lebo `eq140b` zapisuje do `eq140/`) – prvý pokus s 3 behmi
  zastavený 2026-12-15 23:25 pre pamäť (swap 5.9 GB), čiastočné logy `d280/prerusene/`; Bologna MIXP/QFT po `rush`.

### Ďalší krok (poradie)
1. Po `qred` + `qredmix` (5 seedov): QTR15 vs. QT, MIXP, MIXPR15; QD vs. MIXPD, ALL; záťaž kanálov. Ak QTR15 − MIXPR15
   ostane kladné → výber pomáha aj pri rovnakej redundancii; QTR15 = nová odporúčaná konfigurácia.
2. Po `eq140b`: či Q + `--q-cov` dosiahne zisk výberu podľa výbavy susedov (+0.13) bez straty CPM. Ak áno, Q je úplný
   algoritmus (kvalita + záťaž + výbava susedov).
3. Po `d280` a `rush`: zisk QT/QTI1 voči MIXP pri hustote a v špičke (v `dens` pri 280 autách Q − MIX +0.115).
4. Nehoda (`acosta_acc`, `pasubio_acc`): uzavretý pruh → zhluk áut → lokálne preťaženie; ak zostane čas a RAM.
5. Text práce (md + LaTeX): QT ako hlavná podoba, kapitola o skúškach (MIXP), redundancia, zmes výbavy; Denník; push.
6. Koniec fronty: `mixpz` (MIXP v zónach), 500/750/1000 áut.

### Plán do budúcna (nápady na vylepšenie Q)
- spojiť kvalitu, záťaž a výbavu susedov do jedného pravidla (q-cov + q-red s prahom podľa CBR),
- DCC offload len s kontrolou kvality cieľovej technológie (v zónach offload škodil),
- prah `--q-red` podľa vlastnej záťaže / počtu susedov namiesto pevného 0.15,
- overiť na Bologni (Acosta, Pasubio) najlepšiu konfiguráciu proti MIXP.

## História: fronta dokončená 2026-12-12

Všetky série sú hotové a vyhodnotené (Denník v `CLAUDE.md`): sens, envx, qt, qtz, px2, dens, ext, extz, qf,
Bologna (acosta 15, pasubio 15, acosta_env 12, pasubio_env 12) a big1000 (Q, MIX, 1000 áut). Spúšťače rád
(`xgregorm_tmp_lane.sh`, `xgregorm_tmp_bologna.sh`) a strážca pamäte `xgregorm_tmp_guard.py` sú zmazané.

- big1000 MIX padal na chybe 5G-LENA „Cannot TX while RX“ (opravené 2026-12-11, `nr-spectrum-phy.cc`, `XGREGORM-NRHDX`).
- big1000 potrebuje ~25 GB (RAM + swap) na beh; spúšťané v user scope
  `systemd-run --user --scope -p MemoryHigh=21300000000 -p MemorySwapMax=16G` (1 beh naraz).
- Swapfile `/swapfile_xg` (8 GB, root) ostal na disku; 2026-12-27 znova zapnutý pre 1000 áut (do reštartu WSL).
- **Ďalší krok:** text diplomovej práce `xgregorm_diplomova_praca.md` + `xgregorm_literatura.bib` (neskôr do LaTeX šablóny).

## História: stav 2026-11-17

Po pripomienkach z obhajoby (podrobne v Denníku 2026-11-17 v `CLAUDE.md`):

- **upratanie:** zmazané nepoužité súbory, voľby `--ped` a `--nr-sensing`,
- **prezentácia a Word:** 802.11p namiesto Wi-Fi, záložná snímka 17 o presnom čase, nová časť Wordu
  `xgregorm_prezentacia/zdroj/rozsirenia.md`,
- **presný čas:** séria `clk` (`--clock-err`, `xgregorm_clk_eval.py`) ukázala, že výber nezávisí od presnosti hodín,
- **1000 áut:** `--cc-grid 5 --enb 9 --nr-max-loss --nr-cache-ttl --nr-fading`; opravený únik pamäte v GeoNet autorov;
  overené na 140 autách (`scal140`, `xgregorm_scal_eval.py`); séria `big1000` (Q a MIX, 1000 áut, 45 s),
- **OMNeT++ 6.0.3 + Veins 5.2:** v `~/omnet`, projekt `xgregorm_omnet/` (ten istý scenár, porovnanie s ns-3,
  mestský kanál 3GPP, spoločné jadro pravidla kvality `xgregorm-qos-core.h`).

Spustené 2026-11-17 a ešte môžu bežať: `big1000` (asi do 19:00) a doplnenie `clk` o seedy 204-205 (asi do 16:15).
Po prerušení pokračovať: `xgregorm_logs/xgregorm_start.sh $PWD/xgregorm_logs/<seria>.json`, hotové behy sa preskočia.

## 0b. Stav z 2026-11-06 23:30

**Fronta je dokončená.** Dobehli všetky série vrátane `idea1` a `idea26` (spolu 130 behov, žiadny nezlyhal), nič nebeží. Výsledky nápadov 1-6 sú v Denníku 2026-11-06 a celkový záver fronty v pláne za časťou 9. Ďalší krok rozhodne používateľ (písanie práce alebo nové série). Odstavec nižšie ostáva ako história.

## 0a. Stav z 2026-11-04

Platí plán `xgregorm_PLAN_PREDIKCIA.md` a fronta v jeho časti 9, výsledky v Denníku v `CLAUDE.md`. Séria `ser.sh` (RE až MP) a porovnanie DCC sa v starej konfigurácii **nedopúšťajú**: kalibrácia ukázala, že konfigurácia so 3 Mbit/s a NR 40 MHz bola skreslená. Základná konfigurácia je C6U + `--wifi-rx-min -88`.
Počítač: Ryzen 7 9800X3D, WSL 12 vlákien, 20 GB (`.wslconfig` 22 GB, uplatní sa po `wsl --shutdown`). Hotové série: dev, dev2 až dev7, výber algoritmu na záznamoch a finálna séria `final1` + `final2` (záverečné porovnanie v Denníku 2026-11-06). Výsledok dev7: naučené stromy aj bandit kritérium nesplnili, najlepšia realizovateľná politika ostáva Q.
**Beží (od 2026-11-04 05:52, odhad spolu ~71 h):** `final1` (120 behov), potom sama `final2` (80) a `idea1` (40) a potom `idea26` (90 behov = `idea2` až `idea6` spojené do jednej série, aby nestáli jadrá), reťaz `xgregorm_logs/xgregorm_chain4.sh` (`chain2` a `chain3` zrušené 2026-11-06). Po prerušení, napr. reštarte Windows: `xgregorm_logs/xgregorm_start.sh $PWD/xgregorm_logs/<seria>.json` pre rozbehnutú sériu a potom znova `xgregorm_chain2.sh` na pozadí; hotové behy sa preskočia. Počas behu sa nesmie meniť C++ ani `xgregorm_gen_scenario.py`. Skripty vyhodnotenia meniť možno.

Časti 1 až 4 nižšie opisujú stav z 2026-11-02 a ostávajú ako história.

## 1. Kde sa to zastavilo

Séria s plným realizmom bola zámerne zastavená **2026-11-02 o 15:39** kvôli prenosu na výkonnejší počítač.

| Beh | Autá | Výber technológie | Stav |
|---|---|---|---|
| LA, LE, LP | 140 | žiadny, kvalita, predikcia | hotové, výsledky v Denníku |
| RA | 280 | žiadny | hotové, výsledky v Denníku |
| **RE** | 280 | kvalita | **zastavené v 32. s zo 60**, treba pustiť znova od začiatku |
| RP | 280 | predikcia | nespustené |
| MA, ME, MP | 280, zmes výbavy | žiadny, kvalita, predikcia | nespustené |
| Porovnávací test DCC | 140 a 280 | žiadny, kvalita, predikcia | nespustený, prepínač ešte nie je v kóde |

ns-3 nevie pokračovať z rozbehnutého behu, takže čiastočné RE sa nedá použiť. Jeho výstup ostal len na kontrolu
v `xgregorm_logs/RE_prerusene_pri_32s.txt` a meranie sa začína až od 30. s.

## 2. Trvanie behov a koľko ich išlo naraz

Pôvodný počítač: WSL2, 8 logických jadier, 7.8 GB RAM. Čas = reálny čas z logu (`Wall clock`). Pamäť = najviac použitej
RAM v celom systéme podľa `xgregorm_logs/mem.log` (nameraná raz za minútu; bez simulácie ~0.8 GB).

| Beh | Naraz | Čas | Pamäť systému |
|---|---|---|---|
| LA | 3 | 1 h 08 min (4062 s) | 6.2 GB spolu za 3 behy, ~1.8 GB na beh |
| LE | 3 | 1 h 21 min (4840 s) | to isté |
| LP | 3 | 1 h 20 min (4827 s) | to isté |
| RA | 1 | 3 h 07 min (11 198 s) | 6.8 GB, ~6 GB na beh |
| RE, zastavené v 32. s | 1 | 2 h 26 min skutočného výpočtu | 5.7 GB zatiaľ |

- **RE:** log ukazuje 15 941 s, ale v tom je **pauza 1 h 59 min** (12:32 až 14:31, medzera v `mem.log`, procesy v tom čase
  nebežali; najskôr uspaný počítač). Skoršia informácia „~4 h 20 min“ túto pauzu zahŕňala.
- **Limit 7.8 GB:** 140 áut najviac 3 naraz, 280 áut len 1. Staršie pokusy: 2 behy s 280 autami a 4 behy (2026-10-20) vyčerpali pamäť.
- **Bez `--coex`, DCC a telefónov** trval beh s 280 autami 1 h 58 min (A) a 2 h 56 min (E), s `--coex` 2.4-3.1 h.

### Odhad pre počítač s 32 GB (neoverený)

| Prostredie | Pamäť pre simuláciu | 280 áut naraz |
|---|---|---|
| Linux priamo | ~30 GB | **4** (5 by nechalo príliš malú rezervu) |
| WSL2 s `memory=28GB` v `.wslconfig` | 28 GB | **4** |
| WSL2 bez nastavenia (zvyčajne polovica RAM) | ~16 GB | **2** |

Jeden beh nevyužije viac než približne jedno jadro, takže viac jadier nezrýchli beh, iba dovolí viac behov naraz.
Počet jadier druhého počítača nie je známy, `JOBS` nemá byť väčší než ich počet. Pri prvom spustení sledovať `mem.log`.

## 3. Prenos na druhý počítač

**Presný aktuálny postup je v `xgregorm_PRENOS_NA_NOVY_PC.md`, má prednosť pred príkazmi nižšie.** Archívy sú v súkromnom GitHub Release `prenos-2026-11-02`.

**Samotný `git clone` nestačí.** `.gitignore` vynecháva veľkú časť ns-3 (napr. `src/lte`, `src/core`, `src/wifi`,
`src/internet`, `build-support`) a moja oprava `src/lte/model/nr-sl-ue-rrc.cc` je v gite len ako diff. Preto prenos cez **archív `~/VaN3Twin/xgregorm_prenos.tar.gz`**,
ktorý obsahuje všetko okrem `build/`, `cmake-cache/` a starých `.pcap`.

Zdrojové prostredie: Ubuntu 24.04.5, gcc 13.3.0, CMake 3.28.3, Python 3.12.3, SUMO 1.18.0, profil `optimized`.

```bash
mkdir -p ~/VaN3Twin && tar -xzf xgregorm_prenos.tar.gz -C ~/VaN3Twin
cd ~/VaN3Twin/ns-3-dev

# 1. závislosti (xgregorm_logs/apt_balicky.txt = ručne nainštalované balíky pôvodného systému)
./sandbox_builder.sh install-dependencies

# 2. SUMO 1.18.0 skompilované zo zdrojákov v Release, nie z repozitára Ubuntu (má zapnuté asserty, viď CLAUDE.md)
#    pôvodne: /usr/local/bin/sumo, SUMO_HOME=/usr/local/share/sumo
sumo --version

# 3. prvá kompilácia, build/ sa neprenáša (mimo tohto kroku build/ nikdy nemazať)
CXXFLAGS="-include cstdint" ./ns3 configure --build-profile=optimized --enable-examples --disable-python --disable-werror
./ns3 build

# 4. overenie krátkym behom
python3 xgregorm_gen_scenario.py --vehicles 30 --sim-time 20 --run hybrid

# 5. pokračovanie série: hotové preskočí, dobehne RE, RP, MA, ME, MP
setsid nohup env JOBS=4 ./xgregorm_logs/ser.sh > /dev/null 2>&1 &
```

Pri pokračovaní v Claude Code: spustiť ho v `~/VaN3Twin/ns-3-dev`, `CLAUDE.md` sa načíta sám a odkazuje sem. Pamäť Claude je
skopírovaná v `xgregorm_logs/claude_pamat/`. Prepis konverzácie bol len v archíve z 2026-11-02 (GitHub Release
`prenos-2026-11-02`), z disku zmazaný 2026-11-17 ako nepotrebný.

## 4. Čo robiť ďalej

1. Dobehnúť sériu (krok 5) a výsledky R a M zapísať do Denníka. Hotovo je, keď existuje `xgregorm_logs/serDone`.
2. **Porovnávací test DCC** (požiadavka používateľa): pridať prepínač škálovania v `xgdcc::toff`
   (`src/automotive/model/Applications/xgregorm-hybrid-socket.h`), kde predvolené správanie ostane bit po bite rovnaké.
   Spustiť s prepínačom vypnutým scenáre L a R (A, E, P) a porovnať SPATEM a CPM cez 802.11p, podiel fronty, PRR,
   podiel NR a presuny po rozbehu. **Treba zistiť, či za SPATEM 0.156 a výsledok E > A nemôže môj predpoklad**: norma nemá tabuľku Toff
   pre Ton > 1 ms a ja škálujem Toff úmerne Ton, najviac na 1 s.
3. Overiť, prečo je LTE PRB také vysoké (~0.5-0.6 pri ~2-3 Mbit/s v 10 MHz).
4. Spraviť scenár, kde sa kvalita počas merania mení (vlna áut, výpadok). V scenári L po 30. s nenastal žiadny presun,
   takže predikcia nemala o čom rozhodovať.
5. Zopakovať kľúčové porovnania s viacerými seedmi (pravidlo projektu: min. 5 behov). Všetky výsledky hybridu s 280 autami sú zatiaľ z 1 behu.
6. Commit a push: **vždy sa najprv opýtať** (`dp`/`main`, nikdy `origin`).

## 5. Čo všetko sa spravilo od prvého spustenia

Prvý záznam je z 2026-10-07, keď sa overovali scenáre na už nainštalovanom VaN3Twin. Inštalácia pred týmto dátumom zaznamenaná nie je.

| Dátum | Čo sa spravilo | Výsledok |
|---|---|---|
| 10-07 | Repozitár `XGREGORM_DP`, generátor, mapa `xgregorm_mesto`, overenie 5 simulácií autorov | Všetky dobehli, výsledky deterministické |
| 10-07 | Realistické rozmery mapy (bloky 200 m, 1 pruh, obchvat) | 10 áut 51 km/h, 0 teleportov |
| 10-07 | Príčiny nízkeho V2I PRR a brzdenia trafficManagera | Synchronizované CAM; viac RSU sa pretláčalo o rovnaké semafory |
| 10-07 | Lokálne riadenie: každá RSU len svoj semafor | Max státie 107 → 20 s (10 áut) |
| 10-11 | Koordinácia RSU po kábli, oprava NaN slučky, `--seed` | Koordinácia nepomáha, ostáva vypnutá |
| 10-11 | Oprava A: desynchronizácia CAM | V2I PRR 0.660 → 0.996 (10 áut) |
| 10-12 | Algoritmy CAM 1-3 podľa ETSI EN 302 637-2 | Ostala len relevancia (CAM −56 %, bez beaconu −39 %) |
| 10-12 | Hybrid 802.11p + LTE + NR-V2X, výpadky technológií | Prepínanie funguje, pri výpadku 802.11p 100 % CAM na NR |
| 10-13 | ~50 behov prepínania, realizmus dosahu, `--channel 3gpp`, viac buniek | Opravy; viac buniek LTE je v ns-3 nespoľahlivých |
| 10-13 | Pravidlá hustoty P1-P1d | Odstránené, kód v `xgregorm_kod_zaloha/` |
| 10-13 | Mapa city-center (9 križovatiek, 3 pruhy) | Predvolených 600 áut v SUMO, 0 teleportov |
| 10-14 | Meranie záťaže (CBR, PRB, odhad SL-CBR), výkon podľa záťaže, PIR | Len meranie, správanie bez zmeny |
| 10-19 | Farby áut podľa technológie, výpis LIVE, test 500 áut | LTE pri výpadku 802.11p spomalí (p50 19 → 205 ms) |
| 10-20 | Opravy 5G-LENA pri > 255 NR zariadeniach | 500 áut nepadá, pri 100 % áut na NR výpočtovo nepoužiteľné |
| 10-20 | **Prvý šum:** budovy, mestský kanál | Do 100 m kópia 802.11p 0.83, NR 0.996 |
| 10-20 | Podpis správ, SPaT/MAPEM, CPM | CAM 118 → 241 B; CBR 0.03 → 0.25 |
| 10-20 | Výber podľa záťaže, prevádzka v bunke LTE | CBR ≥ 0.3: 37 → 24 % času, PRR bez zmeny |
| 10-20 | Výber podľa nameranej kvality | PRR 0.892 → 0.899 |
| 10-23 | Oprava obrátených fáz semaforov | Na konci behu 9.5 → 32 km/h |
| 10-23 | Rýchle úniky, šumové číslo NR 9 dB, rušenie LTE +3 dB | Doručenie 150-200 m: 0.59 → 0.37 |
| 10-23 | `--warmup`, meranie strát pri prepnutí | 280 áut, 30-60 s: PRR 0.903 → 0.918 s výberom podľa kvality |
| 11-02 | Vzájomné rušenie 802.11p a NR | PRR bez výberu 0.903 → 0.890 |
| 11-02 | Prediktívny výber | S rušením 0.913, kvalita 0.909, bez výberu 0.890 (1 beh, rozdiel v rozptyle) |
| 11-02 | DCC, limit CR, zmes výbavy, telefóny, šírka LTE | Krátke testy, potom séria nižšie |
| 11-02 | Séria s plným realizmom: L hotové, RA hotové | L: 0.946 / 0.967 / 0.967; RA: 0.901, SPATEM cez 802.11p 0.156 |

**Stav kódu pri zastavení:** všetko commitnuté a pushnuté na `dp`/`main` (2026-11-02, commit `0297e48c` a tento zápis). Prepis konverzácie je len v archíve.

## 6. Čo je v `xgregorm_logs/`

| Súbor | Obsah |
|---|---|
| `ser.sh` | Skript série, pokračuje po prerušení, `JOBS` = behov naraz |
| `LA.log`, `LE.log`, `LP.log`, `RA.log` | Úplné výstupy hotových behov |
| `mem.log` | Pamäť každú minútu počas série |
| `apt_balicky.txt` | Ručne nainštalované balíky pôvodného systému |
| `claude_pamat/` | Kópia pamäte Claude |
