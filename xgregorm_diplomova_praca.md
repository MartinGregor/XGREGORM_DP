---
title: "Výber rádiovej prístupovej technológie v hybridných sieťach vozidiel podľa nameranej kvality doručenia"
author: "Bc. Martin Gregor (xgregorm)"
lang: sk
bibliography: xgregorm_literatura.bib
---

<!--
Pracovná verzia textu diplomovej práce (Markdown, citácie v tvare [@kluc] podľa xgregorm_literatura.bib).
Neskôr sa prevedie do šablóny LaTeX. Čísla sú prevzaté z Denníka v CLAUDE.md a z vyhodnocovacích súborov
v xgregorm_logs/ (uvedené pri každej tabuľke).
-->

# Abstrakt

Kooperatívne inteligentné dopravné systémy (C-ITS) potrebujú, aby si vozidlá a cestná infraštruktúra spoľahlivo
a s malým oneskorením vymieňali správy o polohe, pohybe a okolí. V Európe sa dnes používajú a pripravujú tri rádiové
prístupové technológie: priama komunikácia ITS-G5 (IEEE 802.11p), priama komunikácia NR-V2X cez rozhranie PC5
(sidelink 5G) a komunikácia cez mobilnú sieť LTE/5G (rozhranie Uu). Vozidlo vybavené viacerými rádiami musí pre
každú správu rozhodnúť, ktorou technológiou ju odošle. Väčšina publikovaných metód rozhoduje podľa nepriamych
ukazovateľov, napríklad obsadenosti kanála, vzdialenosti susedov alebo nominálnej kapacity rozhrania.

Práca navrhuje a vyhodnocuje metódu výberu technológie podľa **priamo nameranej kvality doručenia**. Každé vozidlo
z prijatých správ svojich susedov odhaduje, aký podiel správ každá priama technológia doručila načas, teda
v rozpočte 100 ms podľa 3GPP TS 22.186. Na tento účel sa do každej kooperatívnej správy (CAM) pridáva jeden bajt
s poradovým číslom a príznakom technológie, a to do rezervovaného poľa hlavičky GeoNetworking, takže veľkosť správy
sa nemení. Hlavná technológia sa mení pravdepodobnostným pravidlom s hysteréziou, ktoré zabraňuje hromadnému
presunu všetkých vozidiel naraz. Metóda nepotrebuje infraštruktúru, mapu ani synchronizované hodiny. Doplnená je
o rýchlu reakciu na prudký pokles kvality, výber technológie pre správy kolektívneho vnímania (CPM) a predikciu
z mapy kvality, ktorá sa použije len vtedy, keď súhlasí s aktuálnym meraním.

Vyhodnotenie prebehlo v simulátore ns-3 s mikroskopickou dopravnou simuláciou SUMO, v rámci rozšíreného prostredia
VaN3Twin/ms-van3t. Model obsahuje mestský rádiový kanál 3GPP s budovami, vzájomné rušenie 802.11p a NR v pásme
5,9 GHz, riadenie zahltenia podľa ETSI, podpisy správ, infraštruktúrne správy SPATEM/MAPEM, kolektívne vnímanie
a prevádzku telefónov v bunkách LTE. Porovnanie je párové na nezávislých náhodných behoch, v ktorých sa nič
neladilo. Výber podľa nameranej kvality zvýšil podiel doručených CAM v okruhu 100 m oproti náhodnému rozdeleniu
50/50 o 1,8 percentuálneho bodu v ustálenom meste (bez započítania kópií v skúškach len o 0,4 bodu, nepreukázane), o 8 až 13 bodov pri lokálnych zhoršeniach príjmu, o 11,5 bodu
pri 280 vozidlách a o 7,5 bodu pri 1000 vozidlách. Na dvoch publikovaných scenároch mesta Bologna dosiahol
3,3 až 4,4 bodu. Voči náhodnému rozdeleniu s rovnakými skúškami pomáha výber bez umelých zhoršení pri vyťažených
kanáloch: na mape 3 × 3 pri 245 a 280 vozidlách o 6,4 a 8,8 bodu (lepšie všetky štyri metriky), na mape 5 × 5 pri
750 a 1000 vozidlách o 5,1 až 5,3 bodu, na Acoste a v špičke na Pasubiu o 4,1 bodu. Pri nižšej záťaži
preukázateľný zisk nie je. Metóda prekonala obe porovnávané metódy z literatúry: rozhodovací strom Khalida a kol. (2024)
o 15 až 30 bodov a viackriteriálnu metódu DICART (Karoui a kol., 2022) o 3,7 až 17 bodov. Rýchla reakcia uzavrela
50 až 77 % zvyšného rozdielu voči nerealizovateľnej referencii s dokonalou znalosťou. Rovnaké poradie politík
potvrdila nezávislá implementácia v simulátore OMNeT++/Veins.

**Kľúčové slová:** V2X, C-ITS, výber rádiovej prístupovej technológie, IEEE 802.11p, ITS-G5, NR-V2X, sidelink,
hybridná komunikácia, spoľahlivosť doručenia, ns-3, SUMO

# Abstract

Cooperative intelligent transport systems require vehicles and roadside units to exchange awareness and perception
messages reliably and with low latency. Three radio access technologies are currently deployed or being prepared
in Europe: direct ITS-G5 (IEEE 802.11p), direct NR-V2X sidelink (PC5) and the cellular LTE/5G network (Uu).
A multi-radio vehicle must decide which technology carries each message. Most published methods decide from
indirect indicators such as channel busy ratio, neighbour distance or nominal capacity.

This thesis proposes and evaluates a selection method driven by **directly measured delivery quality**. Each
vehicle estimates, from the messages it receives from its neighbours, the share of messages delivered by each
direct technology within the 100 ms budget of 3GPP TS 22.186. To make this possible, a one-byte sequence number and
technology flag is carried in the reserved field of the GeoNetworking basic header, so the message size does not
change. The main technology is switched by a randomised rule with hysteresis that avoids herd behaviour. The
method needs no infrastructure, no map and no synchronised clocks. It is extended by a fast reaction to sudden
quality drops, quality-based selection for collective perception messages, and a map-based prediction that is used
only when the map agrees with the current measurement.

The evaluation uses ns-3 coupled with SUMO in an extended VaN3Twin/ms-van3t framework. The model includes an urban
3GPP channel with buildings, co-channel interference between 802.11p and NR, ETSI congestion control, message
signatures, SPATEM/MAPEM, collective perception and LTE background traffic. Paired comparisons on independent
seeds show that quality-based selection increases the CAM packet reception ratio within 100 m over a random 50/50
split by 1.8 percentage points in a steady city, 8–13 points under local degradations, 11.5 points with 280
vehicles and 7.5 points with 1000 vehicles. On two published Bologna scenarios the gain is 3.3–4.4 points. Against a 50/50 split with the same probing,
the selection helps without artificial degradations when the direct channels are loaded: by 6.4 and 8.8 points
with 245 and 280 vehicles on the 3 × 3 map (all four metrics improve), by 5.1–5.3 points with 750 and 1000
vehicles on the 5 × 5 map, and by 4.1 points on Acosta and in the Pasubio rush hour; at lower load there is no
significant gain. The
method outperforms the two literature methods: the decision tree of Khalid et al. (2024) by 15–30 points and the
multi-criteria DICART method of Karoui et al. (2022) by 3.7–17 points. The fast-reaction extension closes 50–77 %
of the remaining gap to an unrealisable perfect-knowledge reference. The same ranking of policies was reproduced
independently in OMNeT++/Veins.

**Keywords:** V2X, C-ITS, radio access technology selection, IEEE 802.11p, ITS-G5, NR-V2X, sidelink, hybrid
communication, delivery reliability, ns-3, SUMO

# Zoznam skratiek

| Skratka | Význam |
|---|---|
| 3GPP | 3rd Generation Partnership Project, normalizačné združenie pre mobilné siete |
| AoI | Age of Information, vek informácie |
| BTP | Basic Transport Protocol (ETSI) |
| C-ITS | Cooperative Intelligent Transport Systems, kooperatívne inteligentné dopravné systémy |
| CAM | Cooperative Awareness Message, správa o kooperatívnom povedomí |
| CBR | Channel Busy Ratio, podiel obsadenosti kanála |
| CPM | Collective Perception Message, správa kolektívneho vnímania |
| CR | Channel occupancy Ratio, podiel vlastného obsadenia kanála (NR/LTE sidelink) |
| DCC | Decentralized Congestion Control, decentralizované riadenie zahltenia |
| DENM | Decentralized Environmental Notification Message |
| eNB / gNB | základňová stanica LTE / NR |
| GN | GeoNetworking, sieťová vrstva ETSI ITS |
| LOS / NLOS | priama viditeľnosť / bez priamej viditeľnosti |
| LTE | Long Term Evolution (4G) |
| MAPEM | MAP Extended Message, geometria križovatky |
| MCDM | Multi-Criteria Decision Making, viackriteriálne rozhodovanie |
| NR-V2X | New Radio V2X, priama komunikácia 5G cez rozhranie PC5 |
| PC5 | rozhranie priamej komunikácie medzi zariadeniami (sidelink) |
| PIR | Packet Inter-Reception time, čas medzi dvoma prijatými správami |
| PRB | Physical Resource Block, blok rádiových prostriedkov LTE/NR |
| PRR | Packet Reception Ratio, podiel prijatých paketov |
| RAT | Radio Access Technology, rádiová prístupová technológia |
| REM | Radio Environment Map, mapa rádiového prostredia (mapa kvality) |
| RSU | Roadside Unit, cestná jednotka |
| SL-CBR | Sidelink Channel Busy Ratio |
| SPATEM | Signal Phase And Timing Extended Message, stav semafora |
| SUMO | Simulation of Urban MObility |
| TOPSIS | Technique for Order Preference by Similarity to Ideal Solution |
| Uu | rozhranie medzi zariadením a základňovou stanicou mobilnej siete |
| V2I / V2N / V2V / V2X | vozidlo–infraštruktúra / sieť / vozidlo / všetko |

# Úvod

Bezpečnosť a plynulosť cestnej premávky čoraz viac závisí od toho, čo si vozidlá navzájom „povedia“. Vozidlo,
ktoré o sebe pravidelne vysiela polohu, rýchlosť a smer, umožňuje ostatným predvídať jeho pohyb skôr, než ho uvidí
vodič alebo kamera. Cestná jednotka pri semafore oznamuje fázu a jej zostávajúci čas a vozidlá so senzormi zdieľajú
objekty, ktoré zachytili, napríklad chodca za zaparkovaným autom. Tieto služby tvoria jadro kooperatívnych
inteligentných dopravných systémov, ktoré v Európe normalizuje ETSI [@festag2014cits].

Na prenos správ dnes existuje viacero rádiových technológií s rozdielnymi vlastnosťami. ITS-G5, založené na
IEEE 802.11p, pracuje bez centrálneho riadenia a bez infraštruktúry, má malé oneskorenie a je už nasadené vo
vozidlách aj na cestách [@kenney2011dsrc; @etsi_en302663]. Celulárna priama komunikácia, najprv LTE-V2X a dnes
NR-V2X, používa rozhranie PC5 s plánovaným prideľovaním prostriedkov a robustnejším kódovaním. Všeobecne sa jej
pripisuje väčší dosah, cenou je však zložitejší prístup ku kanálu a kolízie pri autonómnom výbere prostriedkov
[@molina2017ltev; @garcia2021tutorial; @ali2021nrv2x]. Mobilná sieť (Uu) dosiahne kamkoľvek s pokrytím. Správu
však musí preniesť cez základňovú stanicu a jadro siete, preto je jej oneskorenie rádovo desiatky milisekúnd
a kapacitu bunky zdieľa so všetkými ostatnými používateľmi. Žiadna z technológií nie je lepšia vo všetkých
situáciách [@abboud2016interworking; @naik2019v2x], preto sa čoraz viac hovorí o **hybridnej komunikácii**:
vozidlo má viac rádií a správy rozdeľuje medzi ne.

Kľúčovou otázkou hybridnej komunikácie je, **ktorou technológiou poslať ktorú správu a kedy**. Ide o problém
výberu rádiovej prístupovej technológie (RAT). Väčšina publikovaných riešení rozhoduje podľa ukazovateľov, ktoré sa
dajú ľahko zmerať, no s kvalitou doručenia súvisia len nepriamo. Patrí sem obsadenosť kanála [@mir2015qosrat],
vzdialenosť a oneskorenie podľa prijatých správ [@khalid2024hybrid], kombinácia voľnej kapacity a oneskorenia
v prístupovej vrstve [@karoui2022dicart] alebo odmena naučená posilňovaným učením [@yacheur2024drl]. V meste sa
však kvalita doručenia mení podľa budov, rušenia, hustoty premávky aj stavu konkrétneho kanála v konkrétnom mieste
a tieto ukazovatele ju zachytia len čiastočne.

Táto práca vychádza z jednoduchej myšlienky: **ak chce vozidlo, aby jeho susedia dostávali správy, nech rozhoduje
podľa toho, ako dobre sa správy k susedom naozaj dostávajú**. Komunikácia v pásme 5,9 GHz je zhruba symetrická.
Vozidlo preto môže z poradových čísel správ, ktoré samo prijíma od susedov každou technológiou, odhadnúť, aký podiel
správ by daná technológia doručila načas aj jeho susedom. Na tomto meraní je postavený navrhovaný výber podľa
nameranej kvality (v práci označovaný **Q**).

## Ciele práce

1. Navrhnúť metódu výberu rádiovej prístupovej technológie pre správy V2X. Metóda musí bežať samostatne v každom
   vozidle a používať len informácie, ktoré vozidlo v skutočnosti má.
2. Vytvoriť simulačné prostredie, v ktorom má výber technológie reálny zmysel. To znamená realistický mestský
   kanál, súbežné rušenie technológií, riadenie zahltenia, plnú záťaž správ a nezávislú prevádzku v mobilnej
   sieti.
3. Porovnať navrhovanú metódu s referenciami bez reaktívnej logiky, s metódami z literatúry a s nerealizovateľnou
   hornou hranicou. Porovnanie má byť štatisticky preukázateľné, na nezávislých náhodných behoch a na viacerých
   scenároch vrátane publikovaných.
4. Overiť, či predikcia kvality (mapa kvality, naučené modely, učenie za jazdy) prináša oproti reaktívnemu
   meraniu ďalší úžitok, a kvantifikovať, koľko úžitku vôbec môže priniesť.
5. Overiť robustnosť metódy voči parametrom, hustote premávky, nepresným hodinám a voľbe simulátora.

## Štruktúra práce

Kapitola 1 opisuje technológie a normy, z ktorých práca vychádza. Kapitola 2 zhŕňa publikované prístupy k výberu
technológie a vymedzuje medzeru, ktorú práca vypĺňa. Kapitola 3 formuluje hypotézy a metodiku vyhodnotenia.
Kapitola 4 opisuje simulačné prostredie a scenáre. Kapitola 5 predstavuje navrhovanú metódu a jej rozšírenia,
kapitola 6 alternatívy, ktoré boli skúmané a vyhodnotené. Kapitola 7 obsahuje výsledky, kapitola 8 diskusiu prínosu
a obmedzení. Záver zhŕňa hlavné zistenia a navrhuje ďalšiu prácu.

# 1 Kooperatívne inteligentné dopravné systémy a technológie V2X

## 1.1 Architektúra a správy C-ITS

Európska architektúra C-ITS, ktorú normalizuje ETSI TC ITS, je vrstvová [@festag2014cits]. Nad prístupovou vrstvou
(rádiová technológia) je sieťová vrstva GeoNetworking, ktorá adresuje pakety geograficky (napríklad „všetkým
v okruhu“, „všetkým v oblasti“) [@etsi_en302636_4_1]. Nad ňou je transportný protokol BTP a vrstva služieb
(facilities), ktorá vytvára správy pre aplikácie. Práca pracuje s týmito typmi správ:

- **CAM (Cooperative Awareness Message)** je pravidelná správa o polohe, rýchlosti, smere a stave vozidla
  [@etsi_en302637_2]. Generuje ju služba kooperatívneho povedomia. Správa sa pošle, keď sa od poslednej CAM
  zmenila poloha o viac než 4 m, smer o viac než 4° alebo rýchlosť o viac než 0,5 m/s, najneskôr však po 1 s
  a najskôr po 100 ms. V meste tak vozidlo posiela 1 až 10 CAM za sekundu, v simuláciách tejto práce priemerne
  asi 3,4 CAM na vozidlo za sekundu. CAM je hlavný nositeľ „povedomia“ o okolí a jej doručenie je hlavná metrika
  práce.
- **CPM (Collective Perception Message)** šíri objekty zachytené senzormi vozidla [@etsi_ts103324]. Vozidlo
  kontroluje každých 100 ms, či má objekt zaradiť (nový objekt, posun o viac než 4 m, uplynutie 1 s). CPM býva
  oveľa väčšia než CAM, pretože jej veľkosť rastie s počtom objektov.
- **SPATEM a MAPEM** posiela cestná jednotka pri semafore [@etsi_ts103301]. SPATEM nesie stav a časovanie fáz
  (typicky 10 Hz), MAPEM geometriu križovatky a jej pruhov (typicky 1 Hz).
- **DENM** je udalostná správa do geografickej oblasti (nehoda, prekážka). V hlavných scenároch práce sa
  nepoužíva.

Každá správa je podpísaná podľa ETSI TS 103 097 [@etsi_ts103097]. Podpis zväčšuje paket o hlavičku s odtlačkom
certifikátu (digest), alebo raz za sekundu o celý certifikát. Pri malých správach ako CAM to výrazne zvyšuje
záťaž kanála.

## 1.2 ITS-G5 / IEEE 802.11p

ITS-G5 je európsky profil prístupovej vrstvy založený na IEEE 802.11p, ktorý je dnes súčasťou IEEE 802.11-2020
v režime „mimo kontextu BSS“ (OCB) [@ieee80211_2020; @etsi_en302663]. Pracuje v pásme 5,855 až 5,925 GHz
v kanáloch so šírkou 10 MHz. Riadiaci kanál G5-CCH má podľa EN 302 663 predvolenú rýchlosť 6 Mbit/s [@etsi_en302663].
Prístup ku kanálu je náhodný (CSMA/CA). Stanica pred vysielaním počúva, a ak je kanál voľný, vysiela. Broadcastové
správy sa nepotvrdzujú ani neopakujú, takže stratená správa je jednoducho stratená. Výhodou je malé oneskorenie,
v prázdnom kanáli zlomky milisekundy, a nezávislosť od infraštruktúry. Nevýhodou je citlivosť na kolízie
skrytých staníc a zhoršenie pri vysokej záťaži kanála.

## 1.3 Celulárna priama komunikácia NR-V2X (PC5)

LTE-V2X (3GPP Release 14) a NR-V2X (Release 16) prenášajú dáta priamo medzi zariadeniami cez rozhranie PC5,
nazývané aj sidelink [@molina2017ltev; @garcia2021tutorial]. V režime 2 si vozidlo prostriedky (podkanály
v čase a frekvencii) vyberá samo, bez základňovej stanice. Norma predpokladá výber založený na sledovaní kanála
(sensing): vozidlo si všíma rezervácie ostatných a vyhýba sa im. Release 17 doplnil aj náhodný výber na úsporu
energie [@ali2021nrv2x]. NR-V2X používa kódovanie LDPC, HARQ a flexibilnú numerológiu. V porovnaní s 802.11p sa
mu všeobecne pripisuje lepšia citlivosť a dosah, presná veľkosť výhody však závisí od modelu kanála a konfigurácie
[@molina2020comparison; @naik2019v2x]. Simulátor 5G-LENA, ktorý práca používa, implementuje NR-V2X režim 2
podľa noriem 3GPP [@patriciello2019lena; @ali2021nrv2x].

## 1.4 Mobilná sieť (Uu)

Cez mobilnú sieť ide správa z vozidla na základňovú stanicu (uplink), ďalej cez jadro siete na server alebo
k cestnej jednotke. Susedným vozidlám by sa musela doručiť cez downlink alebo multicast. V práci sa mobilná sieť
LTE používa ako cesta k infraštruktúre, teda k radiču semafora, a ako cesta pre hlásenia do mapy kvality. Priamu
komunikáciu medzi vozidlami nenahrádza. Oneskorenie cez Uu je v desiatkach milisekúnd a pri vyťaženej bunke
rýchlo rastie. Bunku zdieľajú vozidlá aj ostatní používatelia, napríklad telefóny vo vozidlách, chodci
a kancelárie [@piro2011lte].

## 1.5 Riadenie zahltenia

Pri veľkom počte staníc sa kanál priamej komunikácie zaplní a doručenie klesá. ETSI preto definuje
decentralizované riadenie zahltenia (DCC) pre ITS-G5 [@etsi_ts102687]. Stanica meria podiel času, keď je kanál
obsadený (CBR). V reaktívnom prístupe podľa prílohy A normy prechádza medzi stavmi Relaxed, Active a Restrictive.
Každý stav určuje minimálny odstup medzi vysielaniami (T_off). Pre C-V2X PC5 definuje ETSI TS 103 574 limit
podielu vlastného obsadenia kanála (CR) v závislosti od nameraného SL-CBR [@etsi_ts103574]. 3GPP meria
obsadenosť sidelinku ako SL-CBR, teda podiel podkanálov s výkonom nad prahom [@3gpp_ts38215]. Obsadenosť bunky LTE
sa vyjadruje podielom použitých blokov PRB [@3gpp_ts36314].

## 1.6 Koexistencia technológií v pásme 5,9 GHz

ITS-G5 aj NR-V2X sú určené pre to isté pásmo 5,9 GHz. Ak pracujú na tom istom alebo susednom kanáli, navzájom sa
rušia. ITS-G5 počúva kanál podľa energie a pred cudzím signálom ustúpi. NR-V2X vysiela v pevných časových
intervaloch a ITS-G5 nevníma. Bazzi a kol. ukázali, že pri spoločnom kanáli sa dosah ITS-G5 výrazne zhorší,
zatiaľ čo LTE-V2X je zasiahnutý len málo [@bazzi2020coexistence]. Rozhodnutie Komisie (EÚ) 2020/1426 harmonizuje pásmo 5 875–5 935 MHz pre bezpečnostné aplikácie ITS
technologicky neutrálne [@eu_2020_1426], preto sa skúma buď spoločný kanál s mechanizmami koexistencie
[@etsi_tr103766], alebo rozdelenie pásma na kanály pre jednotlivé technológie. Ďalší zdroj rušenia je vyžarovanie mimo pásma zo susedného
pásma Wi-Fi 6E (5945–6425 MHz), ktoré v EÚ upravuje ECC/DEC/(20)01 a vykonávacie rozhodnutie Komisie 2021/1067
[@ecc_dec_20_01; @eu_2021_1067].

## 1.7 Požiadavky a metriky

3GPP TS 22.186 definuje spoľahlivosť V2X ako podiel správ doručených v rámci požadovaného oneskorenia na danú
vzdialenosť [@3gpp_ts22186]. Pre pokročilé služby uvádza rozpočty oneskorenia od 3 do 100 ms. Práca používa
rozpočet 100 ms, ktorý zodpovedá službám kooperatívneho povedomia. Metodika 3GPP TR 37.885 definuje metriky
podiel prijatých paketov (PRR) v závislosti od vzdialenosti a čas medzi príjmami (PIR) [@3gpp_tr37885]. Vek
informácie (AoI) [@kaul2012aoi] vyjadruje, ako stará je najnovšia informácia, ktorú príjemca o odosielateľovi má.
Pre radič semafora a pre bezpečnosť v križovatke je to prirodzenejšia veličina než samotné PRR.

# 2 Výber rádiovej technológie v hybridných sieťach vozidiel

## 2.1 Prehľad prístupov

Výber RAT vo vozidlových sieťach sa skúma od čias, keď sa 802.11p a LTE vnímali ako konkurenti
[@abboud2016interworking]. Prístupy možno rozdeliť do piatich skupín:

1. **Statické pravidlá.** Technológia je pevne daná pre typ správy, aplikáciu alebo vybavenie vozidla, alebo sa
   správy rozdeľujú v pevnom pomere. Sú jednoduché, nereagujú však na stav siete.
2. **Pravidlá podľa záťaže.** Vozidlo prejde na inú technológiu, keď je kanál preťažený (CBR, dĺžka fronty, PRB).
   Typický príklad je práca Mira a kol. [@mir2015qosrat].
3. **Viackriteriálne rozhodovanie (MCDM).** Viac ukazovateľov (kapacita, oneskorenie, cena) sa váhovo kombinuje,
   napríklad metódou TOPSIS [@hwang1981topsis]. Príklad je DICART [@karoui2022dicart; @karoui2021thesis].
4. **Pravidlá a stromy nad štatistikami príjmu.** Vozidlo počíta štatistiky z prijatých správ (oneskorenie,
   vzdialenosť odosielateľov) a podľa nich vyberie technológiu [@khalid2024hybrid].
5. **Učenie a predikcia.** Posilňované učenie [@yacheur2024drl], kontextové bandity, predikcia kvality z máp
   rádiového prostredia alebo z historických meraní [@brehon2025multirat].

## 2.2 Výber podľa záťaže: Mir a kol. (2015)

Mir, Toutouh, Filali a Alba navrhli algoritmus, ktorý presúva vozidlá medzi ad hoc sieťou 802.11p a LTE podľa
záťaže siete a požiadaviek aplikácie na kvalitu služby [@mir2015qosrat]. Základnou technológiou je 802.11p
a na LTE vozidlo prejde, keď ukazovateľ záťaže prekročí prah. Práca je referencia pre celú skupinu pravidiel
podľa záťaže. Pre porovnanie bola metóda implementovaná ako **LD**: pri obsadenosti kanála 802.11p
nad 0,3 (hranica stavov ETSI DCC) prejde vozidlo na druhú technológiu.

## 2.3 Viackriteriálny výber: DICART (Karoui a kol., 2022)

Karoui, Mamadou a Chalhoub navrhli distribuovaný kontextový výber technológie DICART pre siete C-ITS
[@karoui2022dicart]. Podrobnosti sú v dizertácii M. Karoui [@karoui2021thesis]. Vozidlo hodnotí každé rozhranie
podľa dvoch kritérií: voľnej kapacity (súčin voľného podielu kanála a rýchlosti rozhrania) a oneskorenia
v prístupovej vrstve. Kritériá spája metódou TOPSIS, teda vyberie alternatívu najbližšiu k ideálnemu riešeniu
a najvzdialenejšiu od najhoršieho [@hwang1981topsis]. Oneskorenie sa meria kontrolnými správami, ktoré vozidlo
periodicky posiela oboma rozhraniami. Okno merania sa prispôsobuje rýchlosti vozidla. Autori metódu overili
v simulátore OMNeT++.

## 2.4 Rozhodovací strom nad štatistikami príjmu: Khalid a kol. (2024)

Khalid, Maglogiannis, Naudts, Shahid a Moerman z IDLab (imec, Gentská univerzita) navrhli výber medzi DSRC
(802.11p), C-V2X PC5 a 5G Uu pre každú plánovanú správu [@khalid2024hybrid]. Z CAM prijatých za posledných 5 s
vozidlo počíta priemerné oneskorenie každej technológie, vzdialenosti odosielateľov a hustotu správ.
Rozhodovací strom potom vyberie technológiu. Ak je oneskorenie 802.11p pod limitom a 95 % odosielateľov počutých
cez PC5 je bližšie než dosah 802.11p (125 m), použije 802.11p. Inak, ak sú splnené podmienky pre PC5 (dosah
250 m), použije PC5, inak Uu. Pri rýchlosti nad 100 km/h pridá druhú technológiu. Metóda bola overená na
experimentálnom zariadení a autori uvádzajú zlepšenie oneskorenia, spoľahlivosti a doručenia oproti statickému
použitiu jednej technológie. V práci je implementovaná ako **KH**.

## 2.5 Posilňované učenie

Yacheur, Ahmed a Mosbah použili hlboké posilňované učenie na výber RAT v hybridnej sieti vozidiel
[@yacheur2024drl]. Agent sa učí politiku, ktorá maximalizuje odmenu odvodenú z kvality služby. Takéto prístupy
sú flexibilné, potrebujú však dlhé učenie a ich správanie mimo podmienok, na ktorých sa učili, je ťažko
predvídateľné. Kapitola 6 a výsledky ukazujú, že práve prenos naučeného správania na nevidené podmienky je pri
výbere RAT hlavný problém.

## 2.6 Mapy kvality a predikcia

Mapa rádiového prostredia uchováva namerané hodnoty kvality v priestore. Vozidlo podľa nej môže prepnúť
technológiu ešte pred vjazdom do miesta, kde je jedna z technológií zlá. Bréhon-Grataloup, Kacimi a Beylot
experimentálne skúmali spoľahlivú viac-RAT konektivitu v meste s rozdelením priestoru na mriežku a výberom pred
vstupom do bunky [@brehon2025multirat]. Pre 5G existujú v 3GPP aj mechanizmy predikcie kvality služby, pri ktorých
sieť oznamuje očakávanú kvalitu na trase vozidla [@3gpp_ts23287]. Slabinou máp je, že obsahujú minulosť. Keď sa podmienky zmenia
(nová prekážka, zmena záťaže), mapa vozidlo nejaký čas vedie zle.

## 2.7 Vymedzenie práce voči literatúre

Publikované metódy rozhodujú podľa **nepriamych** ukazovateľov kvality: obsadenosti, oneskorenia, vzdialenosti,
nominálnej rýchlosti. To, čo chce vozidlo dosiahnuť (aby susedia dostali jeho správu načas), priamo nemerajú.
Tabuľka 2.1 zhŕňa rozdiely.

*Tabuľka 2.1: Porovnanie navrhovanej metódy s publikovanými prácami.*

| Vlastnosť | Mir 2015 (LD) | DICART 2022 | Khalid 2024 (KH) | DRL 2024 | **Táto práca (Q)** |
|---|---|---|---|---|---|
| Rozhodovací vstup | záťaž kanála | voľná kapacita, oneskorenie v prístupovej vrstve | oneskorenie, vzdialenosti odosielateľov | odmena QoS | **podiel správ susedov doručených načas, po technológiách** |
| Meria straty? | nie | nie | nie | nepriamo | **áno, z poradových čísel** |
| Réžia | žiadna | kontrolné správy na oboch rozhraniach | žiadna | učenie | 1 bajt v existujúcom poli + skúšky 0,5 Hz |
| Potrebuje synchronizované hodiny | nie | áno (oneskorenie) | áno (jednosmerné oneskorenie) | podľa návrhu | **nie** (relatívne oneskorenie) |
| Ochrana pred hromadným prepnutím | nie | nie | nie | nie | **áno** (pravdepodobnostné prepnutie, hysterézia) |
| Overenie | simulácia, 802.11p + LTE | OMNeT++ | experimentálne zariadenie | simulácia | ns-3 + SUMO s mestským kanálom, koexistenciou a DCC; 2 publikované scenáre; OMNeT++ |
| Porovnanie s inými metódami | jednoduché stratégie | – | statické použitie | heuristiky | **LD, DICART, KH, statické, horná hranica** |

Vlastný prínos práce oproti literatúre spočíva v štyroch bodoch:

1. **Priame meranie spoľahlivosti podľa definície 3GPP** (doručené načas / očakávané) zvlášť pre každú
   technológiu, bez zmeny veľkosti správy a bez infraštruktúry.
2. **Rozhodovacie pravidlo odolné voči hromadnému správaniu** a rozšírenia, ktoré ho zrýchľujú (rýchla reakcia)
   a rozširujú na ďalšie typy správ (CPM).
3. **Kvantifikácia hornej hranice predikcie** pomocou orákul s dokonalou znalosťou. Výsledok ukazuje, koľko
   zostáva na stole pre akúkoľvek predikčnú metódu.
4. **Férové porovnanie** s metódami z literatúry na tých istých scenároch a náhodách, vrátane publikovaných
   scenárov mesta Bologna a nezávislej implementácie v druhom simulátore.

# 3 Hypotézy a metodika vyhodnotenia

## 3.1 Výskumné otázky a hypotézy

Práca odpovedá na tieto otázky:

- **VO1:** Zlepší výber technológie podľa nameranej kvality doručenie správ V2X oproti stavu bez reaktívnej logiky
  (jedna technológia, pevné rozdelenie)? Za akých podmienok je zisk veľký a kedy malý?
- **VO2:** Je výber podľa nameranej kvality lepší než publikované metódy, ktoré rozhodujú podľa nepriamych
  ukazovateľov?
- **VO3:** Koľko by mohla priniesť predikcia kvality (pozeranie dopredu) a koľko z toho dokážu realizovateľné
  prediktívne metódy využiť?
- **VO4:** Je metóda robustná voči nastaveniu parametrov, hustote premávky, presnosti hodín a voľbe simulátora?

Pred spustením vyhodnocovacích behov boli stanovené tieto hypotézy a kritériá:

- **H1 (presnosť predikcie):** predikcia spoľahlivosti na horizonte 3 s má menšiu strednú absolútnu chybu než
  predpoklad „zostane ako teraz“.
- **H2 (načasovanie):** prediktívna politika prepne pred zhoršením, nie až po ňom.
- **H3 (prínos predikcie):** v scenároch s meniacou sa kvalitou má prediktívna politika vyššie PRR než výber
  podľa aktuálneho merania.
- **H4 (kontrola):** v ustálenom scenári bez lokálnych zhoršení je rozdiel medzi prediktívnou a reaktívnou
  politikou približne nulový.
- **H5 (cena):** réžia (hlásenia do mapy, skúšky, prepnutia) je prijateľná vzhľadom na prínos.

Kritérium úspechu nového mechanizmu voči referencii: rozdiel PRR aspoň +0,01 s 95 % intervalom spoľahlivosti,
ktorý neobsahuje nulu, pri nehoršom doručení CPM a nehoršej záťaži LTE. Ak sa testuje viac variantov, p-hodnoty
sa upravia Holmovou metódou [@holm1979].

## 3.2 Rámec porovnania

Mechanizmy výberu sa hodnotia hlavne voči stavu **bez akejkoľvek reaktívnej logiky**:

- **FW:** všetky vozidlá posielajú len cez 802.11p,
- **FN:** len cez NR-V2X,
- **MIX:** každé vozidlo si na začiatku náhodne zvolí jednu z dvoch priamych technológií (50/50) a nemení ju,
- **ALL:** každá CAM ide všetkými technológiami naraz (redundancia bez rozhodovania).

Popri tom sa uvádza rozdiel voči výberu podľa kvality Q, ktorý je hlavnou navrhovanou metódou, a voči metódam
z literatúry. Hornou hranicou sú **orákulá** O0, O3 a O8. Tie poznajú lokálne zhoršenia príjmu presne
a s výhľadom 0, 3 alebo 8 s a nepotrebujú žiadne skúšky. V realite sa takto rozhodovať nedá, ale ukazujú, koľko
sa dá najviac získať.

## 3.3 Metriky

**Hlavná metrika** je skutočné PRR CAM medzi vozidlami do vzdialenosti 100 m. Pre každú odoslanú CAM a každé
vozidlo, ktoré bolo v okamihu odoslania do 100 m od odosielateľa, sa zistí, či CAM dostalo aspoň jednou
technológiou. Polohy pochádzajú priamo zo SUMO v okamihu vysielania. Metrika teda nie je skreslená zastaranou
polohou v tabuľke susedov GeoNetworking, ako je to pri pôvodnom nástroji ms-van3t (kapitola 4.8). CAM poslaná
viacerými technológiami sa počíta raz.

**Vedľajšie metriky:**

- doručenie CPM a SPATEM (podiel očakávaných príjemcov, ktorí kópiu dostali),
- uplink do cestnej jednotky (podiel CAM vozidiel do 100 m od RSU, ktoré RSU prijala),
- vek informácie, ktorú má RSU o vozidlách,
- oneskorenie po technológiách (priemer, p50, p95, p99),
- PIR (p95, p99),
- PRR po vozidlách (5. a 10. percentil, podiel vozidiel s PRR pod 0,9),
- čerstvosť informácie v križovatke: podiel času, keď má vozidlo o vozidle na kolmom ramene križovatky CAM nie
  staršiu než 0,5 alebo 1 s.

**Cena:** počet prepnutí hlavnej technológie na vozidlo za minútu, skúšky na vozidlo za sekundu, obsadenosť
kanálov (CBR 802.11p, SL-CBR NR, PRB LTE) a objem prenesený cez LTE.

## 3.4 Štatistika

Každá konfigurácia sa spúšťa s viacerými náhodnými semienkami (seedmi). Seed určuje náhodné procesy v ns-3
aj v SUMO. Pre daný seed majú všetky politiky rovnakú premávku, rovnaké rozmiestnenie vozidiel a rovnaké
realizácie náhody, ktorá od politiky nezávisí. Porovnanie je preto **párové**. Pre každý seed sa vypočíta rozdiel
metriky medzi dvoma politikami a z rozdielov sa určí priemer a 95 % interval spoľahlivosti podľa
Studentovho t-rozdelenia. Podiel dosiahnuteľného zisku sa určuje bootstrapom [@efron1979bootstrap].

Seedy sú rozdelené na **ladiace** (101–103) a **vyhodnocovacie** (1–10 pre scenáre so zónami, 201–205 pre mesto
bez zón). Parametre metód sa nastavovali len na ladiacich seedoch a pred vyhodnocovacími behmi sa zmrazili.
Definícia každej série (konfigurácie, seedy, kritérium) bola zapísaná pred jej spustením. Výsledky, ktoré
kritérium nesplnili, sa uvádzajú tiež.

# 4 Simulačné prostredie a model

## 4.1 Nástroje

Simulácia siete beží v **ns-3** [@riley2010ns3], diskrétnom simulátore udalostí s podrobnými modelmi
802.11 (YANS/Spectrum), LTE (LENA) [@piro2011lte] a 5G NR vrátane sidelinku (5G-LENA) [@patriciello2019lena;
@ali2021nrv2x]. Pohyb vozidiel a riadenie semaforov zabezpečuje mikroskopický dopravný simulátor **SUMO**
[@lopez2018sumo]. Oba simulátory sú prepojené obojsmerne cez rozhranie TraCI: ns-3 číta polohy, rýchlosti
a trasy vozidiel, aplikácie môžu meniť fázy semaforov.

Základom je otvorený rámec **ms-van3t**, ktorý ns-3 dopĺňa o zásobník ETSI C-ITS (GeoNetworking, BTP, CA služba,
CPM, DENM, kódovanie ASN.1) a o aplikácie V2X [@raviglione2024msvan3t]. Použitá verzia **VaN3Twin** rozširuje
ms-van3t o viac technológií naraz a o koexistenčné scenáre [@pegurri2026van3twin]. Z VaN3Twin práca preberá
zásobník ETSI, prepojenie so SUMO, aplikáciu riadenia semaforov (trafficManager) a konfigurácie 802.11p, LTE
a NR-V2X. Všetko ostatné, čo je opísané v tejto kapitole a v kapitole 5, je vlastná implementácia.

Použité verzie: VaN3Twin (snapshot `0e70bb36`) s vývojovou vetvou ns-3 a modulom 5G-LENA NR-v2.2, SUMO 1.18.0
(skompilované v režime Release), OMNeT++ 6.0.3 a Veins 5.2. Celý zdrojový kód práce, konfigurácie sérií
v tvare JSON, záznamy všetkých behov a vyhodnocovacie skripty sú v repozitári práce, takže každé číslo v kapitole 7
sa dá zopakovať a prepočítať.

Na overenie nezávislosti výsledkov od simulátora bol ten istý scenár implementovaný aj v **OMNeT++**
[@varga2008omnet] s rámcom **Veins** [@sommer2011veins] (kapitola 7.10).

## 4.2 Hybridná architektúra vozidla

Každé vozidlo má tri rozhrania: 802.11p, NR-V2X sidelink (režim 2, bez základňovej stanice) a LTE UE. Cestné
jednotky (RSU) stoja pri každej križovatke so semaforom. Majú 802.11p a NR-V2X a sú pripojené pevnou sieťou
(CSMA 100 Mbit/s) k serveru v jadre mobilnej siete. Radič semafora beží na RSU a riadi len semafor svojej
križovatky podľa počtu vozidiel na jednotlivých príjazdoch, ktorý odhaduje z prijatých CAM.

Kľúčovým prvkom architektúry je **prepínač ciest pod vrstvou GeoNetworking** (obr. 4.1). Služba kooperatívneho
povedomia rozhoduje podľa ETSI, *kedy* sa CAM odošle. Prepínač rozhoduje, *ktorými rozhraniami* odíde. Pre vyššie
vrstvy sa prepínač správa ako jeden soket. Vďaka tomu sa zásobník ETSI nemení a výber technológie je oddelený od
generovania správ. Prijaté správy z 802.11p aj z NR prechádzajú tým istým zásobníkom. Vozidlo prijaté kópie tej
istej CAM rozpozná podľa času vzniku a spracuje len prvú.

```
        Aplikácia (trafficManager klient)  ── CA služba (EN 302 637-2), CPM (TS 103 324)
                         │
                 BTP / GeoNetworking (EN 302 636-4-1)
                         │
            ┌──── prepínač ciest (výber RAT) ────┐
            │                │                   │
        802.11p          NR-V2X PC5           LTE Uu
     (ITS-G5, 6 Mbit/s)  (režim 2, 20 MHz)   (uplink k RSU/serveru)
```
*Obr. 4.1: Hybridný zásobník vozidla. Výber technológie je pod sieťovou vrstvou a nemení generovanie správ.*

V základnej („čistej“) konfigurácii posiela vozidlo každú CAM jednou **hlavnou priamou technológiou**
(802.11p alebo NR). Mobilná sieť sa pridá len vtedy, keď vozidlo potrebuje radič semafora, ale je od RSU ďalej než
150 m. LTE totiž susedné vozidlá nedosiahne. Kópie CAM druhou priamou technológiou idú len ako **skúšky**,
ktorými sa meria kvalita druhej technológie (kapitola 5.4).

## 4.3 Rádiový kanál

Výber technológie má zmysel len vtedy, keď sa kvalita technológií v priestore a čase líši tak, ako v realite.
Práca preto používa **mestský kanál**, v ktorom je kvalita oboch priamych technológií daná rovnakou fyzikou:

- **Budovy.** Generátor scenára vytvorí budovy z blokov medzi ulicami (na mape city-center 357 kvádrov,
  výška 15 až 30 m). Budova rozhoduje, či je spojenie LOS alebo NLOS.
- **Útlm šírením.** 802.11p aj NR-V2X používajú model 3GPP TR 37.885 V2V Urban [@3gpp_tr37885]. Mimo budov sa
  stav LOS/NLOSv určuje pravdepodobnostne podľa vzdialenosti a výšky antén. Model zahŕňa korelované tienenie
  a stav kanála sa obnovuje každých 100 ms. LTE používa model TR 38.901 UMa s budovami [@3gpp_tr38901].
- **Rýchle úniky.** 802.11p má Nakagamiho úniky s parametrom m = 3 do 50 m, 1,5 do 150 m a 1 ďalej
  [@cheng2007channel]. NR používa model rýchlych únikov 3GPP zo spektrálneho modelu 5G-LENA.
- **Šum a výkon.** Šumové číslo NR UE je 9 dB podľa TR 37.885 (5G-LENA má predvolených 5 dB). Rušenie zo
  susedných buniek LTE je vyjadrené rezervou +3 dB. Výkon vozidiel je 23 dBm pre 802.11p aj NR, výška antén je
  1,5 m pre vozidlá, 5 m pre RSU a 25 m pre eNB.
- **Citlivosť 802.11p.** Prah detekcie je −88 dBm, čo zodpovedá požiadavke EN 302 663 pri 6 Mbit/s
  [@etsi_en302663]. Predvolený prah ns-3 (−82 dBm) by 802.11p znevýhodňoval o 6 dB.

## 4.4 Prevádzka

Aby výber technológie prebiehal pri realistickej záťaži, simulácia neobsahuje len CAM:

- **CAM** podľa EN 302 637-2 (generovanie riadené dynamikou vozidla, 100 až 1000 ms),
- **CPM** všetkých vozidiel podľa TS 103 324: kontrola každých 100 ms, objekty do 150 m s priamou viditeľnosťou
  cez budovy, veľkosť 50 + 35 · n B,
- **SPATEM** (10 Hz, 190 B) a **MAPEM** (1 Hz) z každej RSU oboma priamymi technológiami,
- **podpis** podľa TS 103 097 ako model veľkosti: +93 B digest, raz za sekundu +242 B certifikát. Hodnoty sú
  zmerané zo skutočnej kryptografickej implementácie ms-van3t, pri ktorej by bol beh trikrát pomalší.
- **telefóny vo vozidlách:** polovica vozidiel má telefón s uplinkom 20 kbit/s (zapínanie a vypínanie)
  cez LTE bunku so šírkou pásma 10 MHz (50 PRB),
- **realistické okolie** (len v časti scenárov): niekoľko telefónov na vozidlo s Poissonovým rozdelením,
  stojaci chodci s telefónom, kancelárske budovy so skupinami zariadení LTE (útlm prechodu stenou podľa TR 38.901)
  a vyžarovanie Wi-Fi 6E z kancelárií mimo pásma na limite EÚ (−37 dBm/MHz) [@eu_2021_1067].

## 4.5 Riadenie zahltenia a koexistencia

**DCC pre 802.11p** je implementované reaktívne podľa TS 102 687, prílohy A [@etsi_ts102687]. Stav stanice sa
určuje z CBR (priemer dvoch 100 ms okien) s hranicami 0,30, 0,40, 0,50 a 0,65. Po každom rámci je brána
zatvorená na T_off podľa stavu. Pri rámcoch dlhších než 1 ms, pre ktoré tabuľka normy hodnoty nemá, sa T_off
škáluje úmerne dĺžke rámca. Správy čakajú vo fronte podľa priority a novšia správa rovnakého druhu nahradí
čakajúcu. **Limit CR pre NR** sa riadi TS 103 574 [@etsi_ts103574]: pri SL-CBR do 0,3 bez obmedzenia, inak
klesajúci limit podielu vlastného obsadenia.

**Koexistencia.** 802.11p a NR sú v ns-3 dva oddelené kanály. Pri každom vysielaní jednej technológie sa
prijímačom druhej pridá cudzí signál vo výkone, ktorý zodpovedá prekrytiu pásiem, plus únik do susedného pásma
potlačený o ACLR 30 dB [@3gpp_ts38101_1]. Útlm sa počíta samostatným modelom rovnakého typu ako kanál 802.11p.
Pri 802.11p sa cudzí signál započíta do SINR aj do počúvania kanála podľa energie od −65 dBm [@etsi_en302571],
takže 802.11p pred NR ustúpi. Pri NR sa započíta do interferencie sidelinku. Táto implementácia nezasahuje do
jadra ns-3 a je vypínateľná.

Pásmo bolo nastavené ako variant rozdelenia pásma z kapitoly 1.6: **802.11p na 5900 MHz (10 MHz, 6 Mbit/s),
NR-V2X 20 MHz pri 5885 MHz**, teda susedné kanály bez prekrytia. Únik do susedného kanála sa modeluje
mechanizmom koexistencie s ACLR 30 dB. Kalibrácia ukázala, že pri NR so šírkou 40 MHz na tom istom kanáli,
ako má pôvodná konfigurácia VaN3Twin, je NR natoľko zvýhodnené, že všetky vozidlá skončia na NR a nie je o čom
rozhodovať. V zvolenej konfigurácii majú obe technológie porovnateľnú kapacitu a výber má reálnu protiváhu.

## 4.6 Scenáre

**Mesto (city-center).** Vlastná mapa centra s 9 križovatkami so semaformi. Všetky križovatky sú štvorramenné
s tromi pruhmi v každom smere a samostatným ľavým odbočovacím pruhom. Bloky majú 171 až 286 m a ulice sú mierne
posunuté, nejde o pravidelnú šachovnicu. Okolo centra vedie jednosmerný okruh. V centre je 9 RSU a 1 bunka LTE.
Základný počet je **140 vozidiel**. Beh trvá 120 s a štatistiky sa zbierajú od 30. s, po rozbehu premávky.

**Lokálne zhoršenia príjmu (zóny).** Na kontrolovaný test výberu technológie sa používajú kruhové zóny
s polomerom 150 m okolo vybraných RSU. V zóne prijímač stratí 70 % rámcov danej technológie. Zóna modeluje
napríklad lokálny zdroj rušenia alebo stavbu. Nejde o fyzikálny model, ale o kontrolovaný experiment, v ktorom
je známe, kde a kedy je ktorá technológia zlá.

| Scenár | Zóny |
|---|---|
| **T** | bez zón (len fyzika kanála a záťaž) |
| **A** | stále zóny: dve pre 802.11p, dve pre NR |
| **B** | stále zóny na iných miestach |
| **C** | zmeny v čase: do 60 s ako A, 60–90 s rovnaké miesta s vymenenými technológiami, od 90 s ako B |
| **D** | iné rozloženie a iné časy zmien (50. a 85. s), počas návrhu metód nikdy nepoužité |

**Hustota.** Mesto so 70, 140 a 280 vozidlami a rozšírená mapa s 5 × 5 križovatkami, 25 RSU, 9 bunkami LTE
a **1000 vozidlami**.

**Publikované scenáre Bologna.** Na overenie mimo vlastnej mapy práca používa oficiálne scenáre SUMO z mesta
Bologna, ktoré vznikli v projekte iTETRIS [@bieker2015bologna]. **Acosta** je štvrť asi 1,8 × 1,4 km s hodinou
premávky, autobusmi a skutočnými programami semaforov. **Pasubio** je ďalšia časť mesta. Scenár sa prehrá
v SUMO do zvoleného času (Acosta 30. min, Pasubio 5. min), aby premávka bola ustálená. ns-3 potom začne
s vozidlami na ich miestach a so zvyškom ich trás. Mapa, trasy ani semafory sa nemenia. Budovy, ktoré scenáre
nemajú, sú doplnené mimo vozovky a 4 m chodníka. RSU stoja pri semaforizovaných križovatkách (Acosta 16,
Pasubio 15) a mobilnú sieť tvorí 9 buniek. V simulácii je 883 (Acosta) a 704 (Pasubio) vozidiel, naraz asi 550.
Semafory tu idú podľa programov scenára, aby rádio neovplyvňovalo pohyb vozidiel.

## 4.7 Rozsah výpočtov

Jeden beh mesta so 140 vozidlami a 120 s simulácie trval 1 až 1,5 h. Behy na scenároch Bologna (60 s) trvali
2 až 6 h a beh s 1000 vozidlami 8 až 12 h a potreboval asi 25 GB pamäte. Spolu bolo vykonaných niekoľko stoviek behov.
Behy sa spúšťali paralelne vlastným spúšťačom sérií, ktorý po prerušení pokračuje od nedokončených behov a riadi
pamäť cez skupiny cgroup.

## 4.8 Úpravy prevzatého softvéru

Pri tvorbe prostredia bolo nutné opraviť niekoľko chýb v prevzatom softvéri. Opravy sú uvedené len stručne,
pretože nie sú vedeckým prínosom práce. Bez nich by však výsledky neboli platné.

| Komponent | Problém | Riešenie |
|---|---|---|
| aplikácie V2I ms-van3t | vozidlá vzniknuté v rovnakom okamihu vysielali CAM synchronizovane (rovnaké semienko `srand`) a kolidovali | náhodný posun cez generátor ns-3, ako v iných aplikáciách autorov |
| GeoNetworking ms-van3t | únik pamäte: zoznamy CBR v tabuľke polôh rástli s každým prijatým paketom | ukladajú sa len pri zapnutom module DCC autorov |
| 5G-LENA, MAC | pri viac než 255 zariadeniach sa 8-bitové zdrojové ID v SCI opakovalo | plné ID sa prenáša ako značka paketu |
| 5G-LENA, RRC | prijímací kanál sidelinku sa vkladal do zlej tabuľky | oprava tabuľky |
| 5G-LENA, PHY | vysielanie počas dobiehajúceho príjmu ukončilo simuláciu | príjem sa predčasne ukončí (half-duplex) |
| 5G-LENA, sieťové zariadenie | poškodený paket ukončil simuláciu | paket sa zahodí a započíta |
| LTE RRC (ns-3) | neskoré správy RRC pre zrušený kontext UE pri odovzdaní ukončili simuláciu | správy sa zahodia a započítajú |
| meranie PRR v ms-van3t | poloha odosielateľa z tabuľky polôh starej až 1 s | vlastné meranie s polohami zo SUMO |
| riadenie semaforov (trafficManager) | každá RSU riadila všetky semafory v meste a RSU si ich navzájom prepínali; pri prázdnej križovatke delenie 0/0 zacyklilo simuláciu | každá RSU riadi len semafor svojej križovatky; prázdna križovatka sa neprepočítava |
| 802.11p v ms-van3t | broadcast išiel 3 Mbit/s bez ohľadu na nastavenú rýchlosť, prah detekcie −82 dBm | rýchlosť a prah nastaviteľné podľa EN 302 663 (kapitola 7.1) |

Každá oprava je vypínateľná alebo pri nevýskyte chyby nemení výsledok. To bolo overené referenčným behom, ktorého
výstup musí po zmene zostať bit po bite rovnaký.

# 5 Navrhovaná metóda: výber technológie podľa nameranej kvality

## 5.1 Princíp a požiadavky

Navrhovaná metóda Q vychádza z troch požiadaviek:

1. **Rozhoduje každé vozidlo samo.** Metóda nepotrebuje RSU, server ani mapu, pretože priama komunikácia musí
   fungovať aj bez infraštruktúry.
2. **Používa len to, čo vozidlo naozaj má:** obsah a čas správ, ktoré prijalo, vlastné merania kanála, vlastnú
   polohu a trasu. Polohy ostatných vozidiel zo simulátora ani poloha zón nie sú vstupom.
3. **Meria cieľovú veličinu priamo.** Cieľom CAM je, aby ju susedia dostali načas. Spoľahlivosť podľa 3GPP
   TS 22.186 je podiel správ doručených v rámci rozpočtu oneskorenia [@3gpp_ts22186]. Metóda odhaduje práve túto
   veličinu, zvlášť pre každú priamu technológiu.

Vozidlo, samozrejme, nevie, či jeho vlastnú CAM sused dostal. Potvrdenia by stáli ďalšiu prevádzku. Vozidlo však
vidí, ako dobre dostáva CAM **od susedov**. V pásme 5,9 GHz je spojenie medzi dvoma vozidlami približne
symetrické: rovnaká vzdialenosť, budovy, tienenie aj prostredie, v ktorom je rušenie. Podiel CAM, ktoré vozidlo
od susedov prijme načas technológiou *k*, je preto dobrý odhad toho, ako by technológia *k* doručovala jeho
vlastné CAM. Symetria nie je dokonalá, pretože rušenie pri prijímači sa môže líšiť. Odhad však zachytí presne tie
javy, ktoré nepriame ukazovatele nevidia: NLOS za rohom, lokálne rušenie a kolízie v konkrétnom mieste.

## 5.2 Značkovanie správ

Aby prijímač vedel určiť stratené správy, potrebuje poznať poradie správ odosielateľa a technológie, ktorými
každá správa odišla. CAM ani hlavička GeoNetworking také pole nemajú. Základná hlavička GeoNetworking však
obsahuje rezervovaný bajt (pole *Reserved*), ktorý norma vyžaduje nastaviť na 0 a prijímač ho ignoruje
[@etsi_en302636_4_1]. Prepínač ciest doň zapíše:

- bit 7: CAM bola odoslaná cez 802.11p,
- bit 6: CAM bola odoslaná cez NR-V2X,
- bity 0–5: poradové číslo CAM modulo 64.

Veľkosť správy sa tým nemení a zariadenia, ktoré značku nepoznajú, ju ignorujú. Ide však o rozšírenie normy,
pretože pole je formálne rezervované. Pri nasadení by sa značka musela normalizovať, napríklad ako rozšírenie
CAM alebo ako vlastné pole GeoNetworking. Prijímač pri každej kópii zaznamená technológiu, ktorou prišla, značku
a oneskorenie, teda rozdiel času prijatia a času vzniku CAM (pole *generationDeltaTime*).

## 5.3 Odhad spoľahlivosti

Prijímač udržiava pre každého suseda krátky zoznam CAM čakajúcich na vyhodnotenie. CAM sa **uzavrie 200 ms** po
prvom prijatí. Do tej doby mohli prísť jej kópie všetkými technológiami a oneskorená kópia by po rozpočte 100 ms
aj tak nebola načas. Pri uzavretí sa pre každú technológiu *k*, ktorú značka uvádza, pripočíta:

- k **očakávaným** CAM 1 plus počet CAM, ktoré v poradových číslach od posledného vyhodnotenia chýbajú a mali
  ísť technológiou *k*. Predpokladá sa, že chýbajúca CAM išla rovnakými technológiami ako predchádzajúca
  prijatá CAM toho suseda,
- k **doručeným načas** 1, ak CAM prišla technológiou *k* s oneskorením do 100 ms.

Medzera dlhšia než 3 s sa považuje za nový kontakt a chýbajúce CAM sa vtedy nepočítajú. Keďže CAM chodia
najviac 10-krát za sekundu, za 3 s ich odíde najviac 30, takže poradové číslo modulo 64 sa v rámci jedného
kontaktu nemôže pretočiť a počet chýbajúcich CAM je jednoznačný. Do odhadu vstupujú len
susedia do 100 m, teda vzdialenosť, v ktorej sa meria aj hlavná metrika.

Spoľahlivosť technológie *k* je pomer kĺzavých súčtov doručených načas a očakávaných:

$$
\hat{R}_k(t) = \frac{\sum_i w_i(t)\, d_{k,i}}{\sum_i w_i(t)\, e_{k,i}}, \qquad w_i(t) = e^{-(t-t_i)/\tau},
$$

kde $e_{k,i}$ a $d_{k,i}$ sú očakávané a načas doručené CAM vyhodnotené v čase $t_i$. Zabúdanie s časovou
konštantou $\tau = 2$ s sa počíta v krokoch po 100 ms. Odhad je platný, keď má každá technológia v okne aspoň
10 očakávaných CAM (pri τ = 2 s zodpovedá kĺzavý súčet približne CAM za posledné 2 s). Kým odhad nie je
platný, vozidlo nemení hlavnú technológiu.

**Príklad.** Sused S posiela CAM s poradovými číslami 10, 11 a 12. Jeho hlavná technológia je 802.11p.
CAM 11 je skúška, preto odišla oboma technológiami. Vozidlo prijme CAM 10 cez 802.11p s oneskorením 25 ms
a CAM 11 cez NR s oneskorením 18 ms. Kópia CAM 11 cez 802.11p sa stratí. CAM 12 príde cez 802.11p
s oneskorením 140 ms, pretože dlho čakala na bránu DCC. Po uzavretí všetkých troch má 802.11p 3 očakávané
CAM (10, 11, 12) a 1 doručenú načas (10). CAM 11 sa stratila a CAM 12 prišla po rozpočte. NR má 1 očakávanú
a 1 doručenú načas. V tomto krátkom úseku by bola spoľahlivosť 802.11p 1/3 a NR 1/1. V skutočnosti sa súčty
kĺzavo zbierajú od všetkých susedov do 100 m za približne 2 s, teda zo stoviek CAM, takže jednotlivé straty
odhad nerozkolíšu. Neskorá CAM 12 ukazuje, že metóda vníma aj zahltenie: CAM doručená po rozpočte sa počíta
ako zlyhanie, hoci prišla.

**Relatívne oneskorenie.** Oneskorenie sa počíta ako rozdiel časov z dvoch rôznych hodín, prijímača
a odosielateľa. Pri nesynchronizovaných hodinách obsahuje stály posun. Voliteľne preto metóda od surového
oneskorenia odčíta jeho kĺzavé minimum za posledných 10 s zo všetkých správ toho istého odosielateľa. Stály posun
hodín sa tak vyruší a ako oneskorená sa započíta len správa, ktorá prišla neskoro oproti ostatným od rovnakého
odosielateľa. Minimum sa udržiava monotónnou frontou v konštantnom amortizovanom čase.

## 5.4 Rozhodovacie pravidlo

Vozidlo má **hlavnú technológiu**, ktorou posiela CAM. Raz za sekundu vyhodnotí zisk druhej priamej technológie:

$$ g = \hat{R}_{\text{druhá}} - \hat{R}_{\text{hlavná}} . $$

Ak $g \ge m$ (margin $m = 0{,}05$) a druhá technológia nie je zahltená (obsadenosť pod 0,3, teda stav Relaxed
podľa DCC), vozidlo na ňu prejde **s pravdepodobnosťou** $\min(1, g / 0{,}4)$. Obsadenosť 802.11p je CBR
merané podľa TS 102 687. Obsadenosť NR je SL-CBR, ktoré 5G-LENA nepočíta, preto sa odhaduje z dekódovaných
riadiacich kanálov PSCCH ako podiel obsadených podkanálov a slotov za 100 ms. Ide o dolný odhad, pretože
nedekódované prenosy v ňom chýbajú (kapitola 8.3).

Pravdepodobnostné prepnutie má zabrániť **hromadnému správaniu**. Ak všetky vozidlá v oblasti zmerajú, že NR je
lepšie, a naraz naň prejdú, NR sa zahltí, zhorší sa a všetky sa vrátia späť. Systém by tak kmital. Pri náhodnom
prepnutí s pravdepodobnosťou úmernou zisku sa v jednom kroku presunie len časť vozidiel. Zvyšné vidia účinok
presunu v ďalšom meraní a podľa neho sa rozhodnú. Takéto stádové správanie bolo v práci pozorované pri pravidle
podľa záťaže LTE (kapitola 6.1), kde všetky vozidlá vypli zálohu naraz. Margin $m$ a jednosekundová perióda tvoria
hysteréziu, ktorá bráni prepínaniu pri šume odhadu.

**Skúšky.** Na to, aby vozidlo odhadlo kvalitu druhej technológie, musí ňou niečo počuť. Keby každé vozidlo
posielalo len hlavnou technológiou, vozidlá na 802.11p by NR nikdy nepočuli a naopak. Preto vozidlo raz za
2 s (0,5 Hz) pošle kópiu CAM aj druhou technológiou. Kópia nesie značku oboch technológií, takže prijímač
môže porovnať obe cesty na tej istej správe. Skúšky predstavujú hlavnú cenu metódy (kapitola 7.6).

**Rozšírenie o mobilnú sieť.** Mobilná sieť sa do výberu medzi priamymi technológiami nezapája, pretože susedné
vozidlá nedosiahne. Pridáva sa len pre uplink k radiču semafora, keď je vozidlo od RSU ďalej než 150 m.

## 5.5 Rozšírenia

**Rýchla reakcia (QF).** Okno s τ = 2 s a perióda 1 s robia z Q pomalý regulátor. Pri vjazde do zóny so stratou
70 % trvá niekoľko sekúnd, kým sa zhoršenie prejaví v odhade a padne rozhodnutie. QF preto popri dlhom okne
počíta spoľahlivosť hlavnej technológie aj v krátkom okne (τ = 0,5 s) a kontroluje ju každých 100 ms. Ak je
krátke okno horšie než dlhé o viac než 0,15 (pri aspoň 5 očakávaných CAM) a druhá technológia je podľa dlhého
okna lepšia než hlavná v krátkom okne o viac než margin a nie je zahltená, vozidlo prepne hneď, bez losovania.
Prepne najviac raz za sekundu. Prudký pokles je silný dôkaz zmeny podmienok, nie šum. Rýchla reakcia
nekoliduje s ochranou pred hromadným prepnutím, pretože prudký pokles postihuje len vozidlá na danom mieste, nie
celú oblasť.

**CPM podľa kvality (CPM-Q).** V základnej metóde ide CPM hlavnou technológiou ako CAM. CPM sú však veľké a ich
správanie pri zaťažení je iné. Pri CPM-Q sa CPM posiela cez 802.11p, ak 802.11p nie je podľa merania horšie než
NR o viac než margin, inak cez NR. Rozhodnutie je nezávislé od CAM. Záťaž sa tak rozloží medzi obe technológie
a CPM neopustí 802.11p len preto, že CAM našli o kúsok lepšiu cestu.

**Predikcia s kontrolou čerstvosti (PX).** Vozidlá posielajú merania spoľahlivosti a obsadenosti do zdieľanej
**mapy kvality**. Je to mriežka buniek 20 × 20 m so zabúdaním s časovou konštantou 30 s, ktorá by v realite bežala
na serveri a hlásenia by išli cez LTE. Vozidlo zo svojej trasy (navigácia) a rýchlosti určí body, kde bude
o 1, 2 a 3 s, a z mapy odhadne kvalitu v nich. Mapa však obsahuje minulosť. Keď sa podmienky zmenia, mapa
vozidlo zavádza. PX preto mapu použije **len ak súhlasí s aktuálnym meraním**: hodnota v bunke, kde vozidlo
práve je, sa musí s jeho meraním zhodovať do 0,15 pre obe technológie. Pri čerstvej mape:

- prepne vopred, keď mapa na trase sľubuje väčší zisk než teraz a druhá technológia teraz nie je preukázateľne
  horšia,
- zabráni zbytočnému prepnutiu, keď je druhá technológia teraz lepšia, ale na trase bude preukázateľne horšia.

Pri nesúhlase rozhoduje len meranie, rovnako ako pri Q.

**Adaptívna redundancia (QTR15) a kópia pre susedov s inou výbavou.** Rozšírenie `--q-red X` pošle kópiu CAM aj
druhou priamou technológiou, keď je jej nameraná záťaž (CBR 802.11p alebo odhad SL-CBR NR) pod X; predvolene
X = 0,15. Kópia ide len do kanála, ktorý je takmer voľný, takže nikoho nevytlačí. Rozšírenie `--q-cov` pošle kópiu,
keď vozidlo za posledných 1,5 s prijalo CAM od suseda, ktorý má len druhú technológiu; výbava suseda sa pozná
podľa technológie, ktorou jeho CAM prichádzajú. Odporúčaná podoba metódy v meste je **QTR15 = Q + CPM-Q +
`--q-red 0,15`** (kapitola 7.13).

## 5.6 Zložitosť a realizovateľnosť

Pre každého suseda si metóda pamätá niekoľko čísel: posledné poradové číslo a čas, stav kĺzavého minima
oneskorenia a CAM čakajúce na uzavretie (najviac niekoľko). Na vozidlo pripadá dvojica kĺzavých súčtov pre každú
technológiu a okno. Výpočet je pri každej prijatej CAM konštantný a rozhodnutie stojí niekoľko porovnaní raz za
sekundu, pri QF raz za 100 ms. Metóda je teda nenáročná na palubný počítač vozidla.

Jadro metódy je napísané ako samostatná knižnica v jazyku C++17 bez závislosti od simulátora (`xgregorm-qos-core.h`).
Obsahuje záznam CAM, uzavretie, počítanie chýbajúcich poradových čísel, zabúdanie, relatívne oneskorenie,
rozhodnutie Q, QF aj PX. Simulátor dodáva len čas, prijaté značky, oneskorenie, zoznam susedov a náhodné číslo.
Ten istý kód je preto použitý v ns-3 aj v OMNeT++ (kapitola 7.10) a dá sa priamo preniesť do reálnej jednotky OBU.

# 6 Skúmané alternatívy

Navrhovaná metóda nevznikla priamo. Je výsledkom postupného skúmania viacerých prístupov, z ktorých viaceré
neuspeli. Kapitola stručne opisuje tie, ktoré boli vyhodnotené a ktoré pomáhajú pochopiť, prečo je výsledné
riešenie navrhnuté práve takto. Čísla sú v kapitole 7.

## 6.1 Pravidlá podľa potvrdení a podľa záťaže

**Adaptívne pravidlo s potvrdeniami RSU.** Prvá verzia hybridu rozhodovala podľa spätnej väzby z infraštruktúry.
RSU posielala majáky so zoznamom vozidiel, ktorých CAM počula. Vozidlo, ktoré potrebovalo radič semafora a nemalo
potvrdenie, pridalo zálohu cez druhú priamu technológiu a cez LTE. Pravidlo spoľahlivo zvládalo výpadky
technológií, pri ktorých sa nestratila ani jedna CAM. Pri realistickom mestskom kanáli a plnej záťaži však
nepotvrdené vozidlá posielali kópie všetkými technológiami: 60 % CAM odchádzalo všetkými tromi. Jediná bunka LTE
sa tým zahltila. Zálohy LTE stúpli z 22 na 54 % CAM, priemerné vyťaženie bunky bolo 0,48 PRB a oneskorenie p99
presahovalo 1 s. Pravidlo teda presúvalo záťaž na najdrahší zdroj, hoci NR malo rezervu. Navyše potrebovalo
neštandardné majáky RSU. Výsledkom bola **čistá politika**: každá CAM ide jednou hlavnou priamou technológiou
a druhá technológia slúži len na skúšky.

**Pravidlo podľa záťaže.** Pri CBR 802.11p ≥ 0,3 sa časť vozidiel presunula na NR s pravdepodobnosťou
(CBR − 0,25)/CBR. Mechanicky pravidlo fungovalo: čas, keď bolo 802.11p v stave Active, klesol z 37 na 24 %.
Doručenie sa však nezlepšilo (skutočné PRR 0,892 pred aj po), pretože straty 802.11p v meste spôsobuje hlavne
kanál (NLOS za rohom), nie zahltenie. Rovnaké pravidlo pre LTE ukázalo **stádové správanie**: keď bunka prekročila
prah, zálohu vyplo naraz celé mesto. Táto skúsenosť priamo viedla k pravdepodobnostnému prepínaniu v metóde Q.

## 6.2 Predikcia z mapy kvality (PM)

PM nahrádza aktuálne meranie priemerom aktuálneho merania a hodnôt mapy kvality v bodoch trasy o 1, 2 a 3 s.
Hlásenia do mapy idú ako skutočné pakety cez LTE, takže mapa má oneskorenie aj cenu. Predikcia z mapy bola
v zmysle H1 presnejšia než persistencia. Napríklad stredná absolútna chyba odhadu na 3 s pre 802.11p bola 0,070
oproti 0,081 a pre NR 0,039 oproti 0,047 (280 vozidiel, mesto bez zón). Pri stálych zónach mala PM rovnaké PRR
ako Q a o 29 % menej prepnutí. Pri zmenách v čase však preukázateľne škodila, pretože mapa po zmene držala staré
hodnoty. Z tohto zistenia vychádza kontrola čerstvosti v PX (kapitola 5.5).

## 6.3 Naučené modely (GS)

Z behov s politikou Q sa zaznamenala dátová sada vstupov, ktoré vozidlo v skutočnosti má: vlastné merania,
obsadenosti, údaje z prijatých SPATEM (podiel doručených po technológiách), MAPEM a CPM, počty susedov a ich
pohyb, polohu voči semaforu. Cieľom bola skutočná spoľahlivosť technológie o 3 s. Mimo simulácie siete sa porovnali
persistencia („zostane ako teraz“), mapa, Kalmanov filter [@kalman1960], logistická regresia, gradientné
boostovanie stromov (GBM) [@friedman2001gbm], viacvrstvový perceptrón a rekurentná sieť GRU. Test bol vždy na
seede mimo učenia. Najlepšie vychádzal GBM so vstupmi z prijatých správ, bez mapy: 200 stromov, 28 vstupov,
model s veľkosťou 0,4 MB a niekoľko stoviek porovnaní na predikciu.

*Tabuľka 6.1: Spoľahlivosť technológie zvolenej podľa predikcie na 3 s, vyhodnotená na záznamoch (mimo siete).
Učenie na scenároch A, B, C a T, test vždy na seede mimo učenia. Posledný stĺpec je nedosiahnuteľné optimum.
Zdroj: `xgregorm_logs/dev6_algo/`.*

| Test | Persistencia (= Q) | Mapa | Kalman | GBM s mapou | GBM + správy, bez mapy | Optimum |
|---|---|---|---|---|---|---|
| A | 0,7873 | 0,7929 | 0,7872 | 0,7940 | 0,7918 | 0,8069 |
| B | 0,8682 | 0,8687 | 0,8678 | 0,8700 | 0,8690 | 0,8944 |
| C | 0,7779 | 0,7501 | 0,7802 | 0,7800 | 0,7951 | 0,8167 |
| T | 0,8814 | 0,8806 | 0,8818 | 0,8822 | 0,8822 | 0,9099 |

Z tabuľky vyplývajú tri poznatky. Mapa pri zmenách v čase (C) volí horšie než persistencia. Vstupy z prijatých
správ, najmä podiel doručených SPATEM po technológiách, pomáhajú práve pri zmenách. A v ustálenom meste (T)
nepredikuje žiadny model prakticky nič navyše (+0,0008), hoci optimum je o 0,028 vyššie. Rozdiel medzi
persistenciou a optimom tam tvorí najmä náhodný šum, ktorý sa z dostupných vstupov predpovedať nedá. Keď sa
model učil len na niektorých scenároch a testoval na inom (A + B → C), bol horší než persistencia (−0,016).
Prenos na nevidené podmienky je teda hlavnou slabinou naučených modelov.

Na záznamoch zo scenára D, ktorý model nikdy nevidel, model volil lepšie než persistencia (napríklad 0,8234 oproti
0,8194) a mal menšiu chybu (MAE 0,076–0,079 oproti 0,101–0,105). V samotnej simulácii siete (politika **GS**) však
bolo PRR preukázateľne horšie než pri Q. **Lepšia predikcia sa do siete nepreniesla.** Možné vysvetlenie je, že
predikcia zužuje rozdiel medzi technológiami: v scenári D bol rozdiel aspoň 0,05 v 50–55 % prípadov, kým pri
meraní v 72–74 % prípadov. Vozidlo potom reaguje pomalšie. Významnú úlohu hrá aj spätná väzba, ktorú záznamy
nemajú: rozhodnutie vozidla mení záťaž a kvalitu, z ktorej sa učilo.

## 6.4 Učenie za jazdy (bandit)

Výber technológie sa dá chápať ako problém mnohorukého banditu [@auer2002bandit]: vozidlo skúša technológie
(ramená) a učí sa z vlastnej odmeny. Implementovaný bol kontextový bandit s 8 situáciami (pred semaforom, stojí,
husto), zabúdajúcim priemerom doručenia a bonusom za málo skúseností. Bandit dosiahol nižšie PRR než Q.
Väčšinu straty vysvetľoval úbytok skúšok: bandit skúšal o 61–80 % menej. Ani s plným počtom skúšok však Q
neprekonal.

## 6.5 Orákulá: horná hranica predikcie

Na otázku, koľko by predikcia mohla priniesť, odpovedajú referencie s dokonalou znalosťou. **O0** pozná zóny
presne v aktuálnom okamihu, **O3** a **O8** aj na 3 a 8 s dopredu. Nepotrebujú skúšky. Rozdiel O3 − O0 je
najviac, čo môže priniesť akékoľvek pozeranie dopredu. Rozdiel O0 − Q je hodnota dokonalej okamžitej znalosti
oproti meraniu vrátane ceny skúšok.

## 6.6 Jednoduché pravidlá bez merania (nápady 1–6)

Popri reaktívnom výbere sa vyhodnotilo šesť pravidiel, ktoré kvalitu nemerajú a využívajú inú znalosť:

1. **DCC offload:** správa, ktorá by na bráne DCC 802.11p čakala dlhšie než 20, 50 alebo 100 ms, ide cez NR.
2. **Výbava susedov:** pri zmiešanej výbave (vozidlá len s 802.11p, len s NR, s oboma, bez V2X) vozidlo volí
   technológiu, ktorou dosiahne viac susedov zistených z prijatých CAM.
3. **Výbava RSU na trase:** zo statickej mapy vie vozidlo, akú technológiu má ďalšia RSU, a prepne vopred.
4. **Selektívna redundancia:** kópia druhou technológiou len blízko križovatky (do 30, 60 alebo 100 m).
5. **Geometria LOS/NLOS:** pred križovatkou bez priamej viditeľnosti technológia odolnejšia za rohom.
6. **Podľa typu správy:** CAM cez NR, CPM cez 802.11p (I6R).

Ide o jednoduché pravidlá, ktoré sa ponúkajú samy a nemusia byť nové. Ich prínos sa preto uvádza ako meranie
voči referencii bez reaktívnej logiky, nie ako vedecký prínos práce. Kritérium úspechu pre každý nápad bolo
stanovené pred behmi.

# 7 Výsledky

Ak nie je uvedené inak, výsledky sú v konfigurácii z kapitoly 4: mesto city-center, 140 vozidiel, mestský kanál
s budovami, podpis, SPATEM/MAPEM, CPM všetkých vozidiel, koexistencia, DCC, limit CR, telefóny a pásmo
802.11p 6 Mbit/s na 5900 MHz s NR 20 MHz pri 5885 MHz. Behy trvajú 120 s, štatistiky sa zbierajú od 30. s.
**PRR** znamená skutočné PRR CAM medzi vozidlami do 100 m. **CPM** a **SPATEM** sú podiely kópií doručených
očakávaným príjemcom, **uplink** je podiel CAM vozidiel do 100 m od RSU, ktoré RSU prijala. Rozdiely sú párové,
v zátvorke je 95 % interval spoľahlivosti a n je počet seedov.

## 7.1 Kalibrácia prostredia

Pred vyhodnotením metód sa overilo, či prostredie neuprednostňuje jednu technológiu tak silno, že výber nemá
zmysel. Pôvodná konfigurácia mala tri problémy:

- broadcast 802.11p išiel rýchlosťou 3 Mbit/s namiesto 6 Mbit/s, ktoré predpisuje EN 302 663,
- NR malo 40 MHz na tom istom kanáli ako 802.11p (10 MHz),
- prah detekcie 802.11p bol −82 dBm namiesto −88 dBm.

Pri NR so šírkou 40 MHz skončili prakticky všetky vozidlá na NR. Po 30. s sa už žiadne neprepínalo a nebolo o čom
rozhodovať. Po úprave na 6 Mbit/s a NR 20 MHz na susednom kanáli
dosiahlo samotné 802.11p PRR 0,784 a samotná zmena prahu detekcie na −88 dBm ho zvýšila na 0,837 (ladiace
seedy 101–103). Obe technológie majú teraz porovnateľnú kapacitu a výber má reálnu
protiváhu: keď na NR prejde priveľa vozidiel, SL-CBR presiahne 0,3.

## 7.2 Mesto bez lokálnych zhoršení

*Tabuľka 7.1: Mesto bez zón, seedy 201–205 (n = 5). Zdroj: `xgregorm_logs/idea1/`, `lit/lit_eval.txt`.*

| Politika | PRR | CPM | Uplink | CBR 802.11p | SL-CBR NR |
|---|---|---|---|---|---|
| FN (len NR) | 0,752 | 0,735 | 0,860 | 0,033 | 0,567 |
| FW (len 802.11p) | 0,855 | 0,773 | 0,922 | 0,113 | 0,054 |
| MIX (50/50) | 0,890 | 0,853 | 0,955 | 0,074 | 0,357 |
| **Q** | **0,908** | 0,843 | **0,960** | 0,088 | 0,294 |
| ALL (všetkým) | 0,945 | 0,739* | 0,998 | 0,127 | 0,569 |

\* Pri ALL ide každá CPM oboma technológiami. Údaj vyjadruje doručenie jednej kópie, ktoré je pri preplnení
horšie, nie stratu CPM u príjemcu.

Párové rozdiely PRR:

| Rozdiel | PRR | CPM |
|---|---|---|
| Q − FN | +0,156 (+0,142; +0,170) | +0,108 |
| Q − FW | +0,053 (+0,046; +0,060) | +0,070 (+0,059; +0,081) |
| Q − MIX | +0,018 (+0,014; +0,022) | −0,010 (−0,013; −0,007) |
| Q − ALL | −0,037 (−0,042; −0,033) | +0,104 |

Výber podľa kvality je lepší než každá jedna technológia aj než náhodné rozdelenie. Q drží na 802.11p asi 60 %
vozidiel (59,6 % v priemere od 30. s) a NR ponecháva pod hranicou zahltenia (SL-CBR 0,294). Naopak pri FN je NR
zahltené (0,567), a preto je FN najhoršie. Pevné rozdelenie MIX má NR tiež vyťažené viac (0,357). Q teda samo
nájde rozdelenie, ktoré obe technológie využíva rozumne, hoci záťaž priamo neoptimalizuje.

ALL má vyššie PRR, pretože každá CAM má dve šance. Platí za to však zahltením oboch kanálov, horším doručením
každej kópie CPM a SPATEM a 4,2-krát väčšou prevádzkou CAM cez LTE (42 498 oproti 10 154 CAM za beh). Pri Q
klesne oneskorenie medzi vozidlami vrátane čakania na DCC z 28,8 na 24,7 ms pre 802.11p (oproti FW) a z 26,5 na
18,9 ms pre NR (oproti FN), pretože odľahčené kanály menej čakajú.

Jedinou slabinou Q v tomto scenári je o 0,010 horšie doručenie CPM než pri MIX. CPM v základnej metóde ide hlavnou
technológiou CAM, takže Q mierne zvýši záťaž NR. Rozšírenie CPM-Q (kapitola 7.4) túto slabinu odstraňuje.

Na nezávislých seedoch 1–10 finálnej série v tom istom scenári (T) bol rozdiel Q − MIX +0,021 (+0,018; +0,024),
n = 10. Výsledok je teda stabilný naprieč sadami seedov.

**PRR bez skúšok.** Hlavná metrika počíta CAM ako doručenú, ak prišla aspoň jednou technológiou, a skúšky (asi 15 % CAM) idú oboma. Preto sa doplnkovo meralo aj PRR, v ktorom sa pri skúške započíta len kópia hlavnou technológiou (seedy 201–205; Q je pritom bit po bite rovnaké ako v tabuľke 7.1). Skúšky zvyšujú PRR pri Q o 1,4 bodu (+0,014; interval +0,013 až +0,015). Bez nich je rozdiel Q − MIX len +0,004 (−0,001; +0,008) a **nie je preukázateľný**, voči FW ostáva +0,039 (+0,032; +0,046). V ustálenom meste teda zisk Q voči náhodnému rozdeleniu pri CAM pochádza takmer celý z kópií v skúškach, nie zo samotného výberu. Kópie sú skutočné doručenie, susedia správu naozaj dostanú, stoja však asi 15 % CAM navyše. Pri zónach (seedy 1–5) zvyšujú skúšky PRR pri Q o 2,0 až 2,2 bodu, zisk Q − MIX bez skúšok však ostáva veľký a preukázaný: A +0,106, C +0,111, D +0,055. Neskoršie série v kapitole 7.13 merajú PRR bez skúšok a výber porovnávajú aj s náhodným rozdelením s rovnakými skúškami (MIXP).

## 7.3 Lokálne zhoršenia príjmu a horná hranica predikcie

*Tabuľka 7.2: Scenáre so zónami, seedy 1–10 (n = 10), PRR / CPM / uplink. Zdroj: `xgregorm_logs/final1/`,
`final2/`.*

| Scenár | MIX | Q | PM (mapa) | O0 | O3 |
|---|---|---|---|---|---|
| A (stále zóny) | 0,653 / 0,607 / 0,808 | 0,787 / 0,723 / 0,902 | 0,788 / 0,723 / 0,905 | 0,796 / 0,756 / 0,911 | 0,807 / 0,768 / 0,925 |
| C (zmeny v čase) | 0,661 / 0,615 / 0,807 | 0,790 / 0,721 / 0,899 | 0,761 / 0,685 / 0,874 | 0,805 / 0,758 / 0,919 | 0,814 / 0,765 / 0,928 |
| D (nevidený) | 0,734 / 0,700 / 0,836 | 0,815 / 0,756 / 0,905 | 0,800 / 0,734 / 0,892 | 0,836 / 0,809 / 0,931 | 0,842 / 0,814 / 0,939 |

*Tabuľka 7.3: Párové rozdiely PRR (n = 10).*

| Rozdiel | A | C | D |
|---|---|---|---|
| **Q − MIX** | **+0,134** (+0,125; +0,143) | **+0,129** (+0,121; +0,137) | **+0,081** (+0,074; +0,088) |
| PM − Q | +0,001 (−0,003; +0,006) | −0,029 (−0,033; −0,025) | −0,015 (−0,020; −0,010) |
| O0 − Q | +0,010 (+0,006; +0,013) | +0,016 (+0,009; +0,022) | +0,021 (+0,017; +0,025) |
| **O3 − O0** | +0,011 (+0,008; +0,014) | +0,009 (+0,005; +0,012) | +0,007 (+0,005; +0,008) |
| O3 − Q | +0,020 (+0,018; +0,023) | +0,024 (+0,017; +0,031) | +0,028 (+0,025; +0,031) |

Pri lokálnych zhoršeniach je prínos výberu podľa kvality najväčší: **+8 až +13 bodov PRR** oproti MIX. Spolu
s PRR sa zlepší aj CPM (o 0,056 až 0,116) a uplink (o 0,069 až 0,094), oboje s Holmovou korekciou p < 0,001,
a vek informácie RSU je o 0,29 až 0,40 s mladší. Vozidlo, ktoré vojde do zóny zlej pre jeho hlavnú technológiu,
zmeria pokles a prejde na druhú. Pri pevnom rozdelení v zóne stráca.

**Horná hranica predikcie.** Pozeranie dopredu (O3 − O0) prinesie aj s dokonalou znalosťou len +0,007 až +0,011
PRR. Prah 0,01 stanovený vopred prekročí len v scenári A. Väčšiu hodnotu má samotná okamžitá znalosť bez skúšok
(O0 − Q, +0,010 až +0,021). Celkový priestor medzi Q a dokonalou znalosťou s výhľadom je 0,020 až 0,028 PRR.
Q teda dosahuje **75 až 87 % dosiahnuteľného zisku** oproti MIX (A 86,8 %, C 84,3 %, D 74,7 %, bootstrap)
a 79 až 93 % zisku orákula bez výhľadu. **Hypotézu H3 pre mapu kvality výsledky nepotvrdili:** PM je pri zmenách
v čase preukázateľne horšia (C −0,029, D −0,015). Po výmene technológií v zónach v 60. s klesne PM na 0,609,
kým Q na 0,725, lebo mapa drží staré hodnoty. Pri stálych zónach je PM rovnaká ako Q, ale prepína o 29 % menej.

*Tabuľka 7.3a: PRR v úsekoch scenára C (zmena zón v 60. a 90. s), seedy 1–10.*

| Politika | 30–60 s | 60–75 s | 75–90 s | 90–105 s | 105–120 s |
|---|---|---|---|---|---|
| MIX | 0,607 | 0,604 | 0,697 | 0,779 | 0,769 |
| Q | 0,761 | 0,725 | 0,843 | 0,851 | 0,864 |
| PM | 0,764 | **0,609** | 0,766 | 0,855 | 0,865 |
| O0 | 0,775 | 0,768 | 0,834 | 0,867 | 0,868 |
| O3 | 0,790 | 0,772 | 0,840 | 0,869 | 0,870 |

Tesne po zmene (60–75 s) Q dočasne klesne na 0,725 a do 15 s sa vráti nad úroveň pred zmenou. PM klesne až
na úroveň MIX, pretože mapa posiela vozidlá na technológiu, ktorá bola dobrá pred zmenou. Po druhej zmene,
keď sa zóny len premiestnia, mapa nezavádza a PM je rovnaká ako Q.

**Načasovanie (H2)**, ladiace seedy 101–103. Q strávi v zóne na postihnutej technológii 15–19 % času. Prepína s mediánom 4 s po vstupe
do zóny, pred vstupom len 13–16 % prepnutí. PM prepína pred vstupom častejšie (35 %), ale pri zmenách v čase
trávi na zlej technológii viac času. Kladný vplyv mapy na načasovanie teda prekrýva jej zastarávanie.

## 7.4 Rozšírenia metódy

**Rýchla reakcia (QF).** QF rieši práve slabinu, ktorú ukázala analýza H2, teda oneskorenú reakciu na vstup do
zóny.

*Tabuľka 7.4: QF − Q, seedy 1–5 (n = 5). Zdroj: `xgregorm_logs/qf/qf_eval.txt`.*

| Scenár | PRR | CPM | Uplink | Prepnutia [1/vozidlo/min] |
|---|---|---|---|---|
| A | **+0,017** (+0,011; +0,024) | +0,021 | +0,013 | −0,26 |
| C | **+0,018** (+0,013; +0,023) | +0,020 | +0,013 | −0,48 |
| D | **+0,014** (+0,008; +0,019) | +0,012 | +0,009 | −0,35 |
| T | +0,000 (−0,005; +0,006) | −0,001 | – | −0,63 |

QF je v zónach preukázateľne lepšie než Q vo všetkých metrikách, bez zón neškodí a pritom **prepína menej**.
Pravdepodobným vysvetlením je, že vozidlo po rýchlom prepnutí z dobrej technológie už neodchádza, takže
odpadnú opakované pokusy, ktoré Q pri pomalom odhade robí. Toto vysvetlenie sa samostatne neoverovalo. Voči orákulu bez výhľadu je QF v scenári A na úrovni dokonalej okamžitej znalosti (QF − O0 +0,006,
interval +0,000 až +0,012) a v C bez preukázaného rozdielu (+0,001). Zo zvyšného rozdielu Q − O3 uzavrie QF
**77 % (A), 65 % (C) a 50 % (D)**.

**CPM podľa kvality (CPM-Q).** Bez zón (seedy 201–205, n = 5) zlepší CPM-Q (politika QT) oproti Q PRR o +0,018
(+0,015; +0,022) a CPM o +0,012 (+0,007; +0,017). Voči MIX je QT lepšie pri PRR o +0,036 a pri CPM sa už nelíši
(+0,002, nepreukázané). V zónach (C, D, seedy 1–5) CPM-Q zlepší CPM o +0,028 a +0,035 bez zmeny PRR. Je to teda
bezpečné rozšírenie, ktoré odstraňuje jedinú slabinu Q.

**Kombinácia Q + QF + CPM-Q (QFT).** Bez zón (seedy 201–205, n = 5) je QFT voči Q lepšie pri PRR o +0,012 (+0,006; +0,017) a pri CPM o +0,007 (+0,001; +0,013) a prepína menej (1,77 → 1,02 na vozidlo za minútu). Voči MIX je PRR +0,029 (+0,024; +0,034) a CPM −0,003 (nepreukázané). Bez skúšok je QFT − MIX +0,017 (+0,012; +0,023), teda na rozdiel od samotného Q preukázané. Voči QT je však PRR o 0,007 horšie (−0,011; −0,003). V zónach (seedy 1–5) je QFT − Q v A PRR +0,001 (−0,022; +0,024) a CPM +0,036, v C PRR +0,015 (+0,005; +0,025) a CPM +0,024, v D PRR +0,010 (−0,002; +0,021) a CPM +0,029. V C a D má QFT PRR ako QF (−0,003 a −0,004, nepreukázané) a CPM ako QT alebo lepšie. V A je PRR voči QF o 0,016 nižšie (nepreukázané, po seedoch od −0,035 po +0,004). Rozšírenia sa teda nesčítajú: kombinácia zlepší CPM vo všetkých scenároch, PRR však nie je všade na úrovni lepšieho z oboch rozšírení. Príčina sa neoverovala. Zdroj: `xgregorm_logs/qft/qft_eval.txt`, `qft_np_eval.txt`.

**Kombinácia s DCC offload.** Pravidlo, že správa čakajúca na DCC 802.11p dlhšie než 20 ms ide cez NR, zlepšilo
v meste bez zón CPM výrazne (Q + offload: CPM +0,037 oproti Q, s CPM-Q PRR +0,022 a CPM +0,030). V zónach však
škodí: v C je PRR −0,060 (s CPM-Q −0,079), v D s CPM-Q −0,037. Offload totiž pošle správu cez NR bez ohľadu na
nameranú kvalitu NR, teda aj do zóny, kde je NR zlé. Offload preto nie je súčasťou odporúčanej konfigurácie.
Má zmysel len vtedy, keď sa podriadi meraniu kvality cieľovej technológie.

**Predikcia s kontrolou čerstvosti (PX).** Na desiatich seedoch (n = 10) je PX pri stálych zónach preukázateľne
lepšia než Q: PRR **+0,0093 (+0,0071; +0,0116)**, CPM +0,013, uplink +0,010, SPATEM +0,003. Pri zmenách v čase
neškodí: C +0,0018 (−0,002; +0,006), D +0,0032 (−0,001; +0,007). Bez zón je rozdiel −0,0009, nepreukázaný.
Oproti mape bez kontroly (PM) je PX lepšia v C o +0,030 a v D o +0,018. Podiel dosiahnutého zisku voči O3
v scenári A stúpne z 86,8 % (Q) na 92,9 %. PX je teda **prvá realizovateľná predikcia, ktorá je pri stálych
lokálnych zhoršeniach preukázateľne lepšia než reaktívny výber a pri zmenách v čase neškodí**. Prínos je však
malý (asi +0,01 PRR), čo zodpovedá malej hornej hranici výhľadu z kapitoly 7.3. QF je oproti PX lepšie vo
všetkých scenároch so zónami (A +0,007, C +0,017, D +0,011, všetko preukázané). **Rýchla reakcia teda prináša
viac než predikcia.**

**Odporúčaná konfigurácia** je preto **Q + rýchla reakcia + CPM podľa kvality**. Kombinácia všetkých troch
v jednom behu sa nevyhodnotila. Jednotlivé rozšírenia pôsobia na rôzne veci (rýchlosť reakcie pre CAM, voľba
cesty pre CPM), ich spoločný účinok však nie je zmeraný a nemožno ho jednoducho sčítať.

## 7.5 Spravodlivosť a informácia v križovatke

Priemerné PRR môže skrývať, že niektoré vozidlá sú na tom zle. Preto sa PRR počítalo aj po vozidlách. Pre
bezpečnosť v križovatke sa navyše meral **vek poslednej CAM**, ktorú má vozidlo o vozidle na kolmom ramene tej
istej križovatky (10 až 70 m od stredu), vzorkovaný každých 100 ms.

*Tabuľka 7.5: Mesto bez zón, seedy 201–203. PRR po odosielateľoch (5. / 10. percentil, podiel vozidiel
s PRR < 0,9) a čerstvosť informácie v križovatke (podiel času s CAM nie staršou než 0,5 / 1 s, podiel dvojíc
bez akejkoľvek CAM). Zdroj: `xgregorm_logs/ext/ext_eval.txt`.*

| Politika | PRR 5. / 10. perc. | vozidlá < 0,9 | ≤ 0,5 s | ≤ 1 s | nikdy |
|---|---|---|---|---|---|
| FW | 0,764 / 0,793 | 78 % | 0,734 | 0,917 | 1,8 % |
| MIX | 0,830 / 0,847 | 54 % | 0,754 | 0,922 | 3,0 % |
| **Q** | **0,846 / 0,866** | **31 %** | **0,782** | **0,957** | **0,8 %** |
| KH | 0,677 / 0,698 | 99,5 % | 0,664 | 0,841 | 4,7 % |

Q zdvihne najmä najhoršie vozidlá. Podiel vozidiel pod 0,9 klesne voči MIX o 23 bodov (−30 až −16).
V križovatke má vozidlo čerstvú informáciu (do 1 s) o vozidle na kolmom ramene v 95,7 % času (MIX 92,2 %)
a dvojíc, ktoré o sebe nevedia vôbec, je asi štvrtina oproti MIX (0,8 oproti 3,0 %). V scenároch so zónami je efekt ešte výraznejší. 10. percentil
PRR po vozidlách stúpne voči MIX o +0,200 (C) a +0,156 (D) a čerstvá informácia v križovatke o +0,116 a +0,084
(seedy 1–3, `extz_eval.txt`).

## 7.6 Citlivosť na parametre a hodiny

*Tabuľka 7.6: Zmena jedného parametra Q, scenár C, seedy 1–5 (n = 5), rozdiel voči predvolenému nastaveniu.
Zdroj: `xgregorm_logs/sens/sens_qt_eval.txt`.*

| Zmena | PRR | Poznámka |
|---|---|---|
| margin 0,02 (predvolené 0,05) | +0,001 (−0,002; +0,004) | bez vplyvu |
| margin 0,10 | −0,003 (−0,009; +0,004) | o 0,25 prepnutia na vozidlo za minútu menej |
| skúšky 0,2 Hz (predvolené 0,5) | −0,013 (−0,016; −0,010) | málo meraní druhej technológie |
| skúšky 2 Hz | +0,049 (+0,039; +0,059) | väčšina CAM ide oboma cestami, nejde o čistý zisk pravidla |
| rozpočet 50 ms (predvolené 100) | −0,013 (−0,018; −0,007) | CPM −0,015 |
| rozpočet 200 ms | −0,009 (−0,015; −0,003) | |
| bez rozpočtu (mesto bez zón, seedy 201–205) | −0,0021 (−0,0054; +0,0012) | prepnutia 1,77 → 0,99 na vozidlo za minútu |

Margin je necitlivý. Menej skúšok aj iný rozpočet oneskorenia preukázateľne škodia, predvolené hodnoty sú teda
rozumné. Rozpočet 100 ms zodpovedá TS 22.186. Prísnejší rozpočet hodnotí ako zlú aj technológiu, ktorá doručuje
s krátkym čakaním na DCC, voľnejší zase prehliada zahltenie. Skúšky pri 2 Hz zvyšujú PRR len preto, že
pri 2 skúškach za sekundu ide väčšina CAM oboma technológiami a PRR počíta doručenie aspoň jednou. Zvýši sa tým
záťaž a zhorší CPM (−0,015).

**Cena metódy (H5).** Pri predvolených 0,5 Hz pošle vozidlo 0,49 až 0,50 skúšky za sekundu, teda asi 15 % CAM
ide oboma priamymi technológiami. Hlavná technológia sa mení 1,0 až 1,8-krát na vozidlo za minútu (pri hustej
premávke len 0,3 až 0,4). Prevádzka cez LTE (bajty CAM aj vyťaženie PRB) sa medzi Q a referenciami bez reaktívnej
logiky v žiadnom porovnaní preukázateľne nelíšila. Metóda nepotrebuje žiadne ďalšie správy. Mapa kvality pri PM
a PX pridáva hlásenie cez LTE raz za sekundu.

**Presnosť hodín.** Ak má každá stanica hodiny posunuté o náhodnú hodnotu N(0; 50 ms), oneskorenia sa merajú
s chybou a odhad kvality v autách klesne (802.11p 0,875 → 0,725, NR 0,879 → 0,787). PRR sa však preukázateľne
nezmení: −0,0028 (−0,0074; +0,0018), n = 5. Chyba totiž zníži odhad oboch technológií podobne. Pri relatívnom
oneskorení (kapitola 5.3) chybu hodín metóda úplne vyruší. Na seede 201 je odhad kvality s chybou hodín 50 ms 0,878 / 0,882,
rovnako ako s presnými hodinami (0,879 / 0,882), a počet prepnutí je tiež rovnaký (1,76 oproti 1,77 na vozidlo za
minútu). **Metóda teda nepotrebuje synchronizované hodiny**, na rozdiel od metód, ktoré rozhodujú podľa
jednosmerného oneskorenia [@khalid2024hybrid; @karoui2022dicart].

## 7.7 Hustota premávky

*Tabuľka 7.7: Q − MIX podľa počtu vozidiel. Mesto bez zón, 70–280 vozidiel: seedy 201–203. 1000 vozidiel:
mapa 5 × 5 križovatiek, 25 RSU, 9 buniek LTE, 45 s, od 25 s, seed 1. Zdroj: `xgregorm_logs/dens/dens_eval.txt`,
`big1000/big1000_eval.txt`.*

| Vozidlá | PRR Q / MIX | Q − MIX PRR | Q − MIX uplink | Q − MIX CPM |
|---|---|---|---|---|
| 70 | 0,934 / 0,920 | +0,013 (+0,001; +0,026) | +0,005 | −0,004 (n. s.) |
| 140 | 0,908 / 0,890 | +0,017 (+0,007; +0,027) | +0,002 (n. s.) | −0,011 |
| 280 | 0,851 / 0,736 | **+0,115** (+0,087; +0,143) | **+0,094** | **+0,030** |
| 1000 | 0,681 / 0,606 | **+0,075** (n = 1) | **+0,061** | +0,006 |

**Prínos výberu podľa kvality rastie s hustotou.** Pri riedkej a strednej premávke sú obe technológie väčšinou
v poriadku a zisk je okolo 1,5 bodu. Pri 280 vozidlách sú kanály preťažené. Pevné rozdelenie nemôže
reagovať na to, ktorá technológia je v danom mieste a čase preťaženejšia, kým Q záťaž medzi technológie
presúva podľa nameraného doručenia (presuny 0,32 na vozidlo za minútu). Q ich presunie a zlepší všetky metriky vrátane CPM
a SPATEM (+0,056). Pri 1000 vozidlách sú preťažené oba priame kanály (SL-CBR NR ≥ 0,3 v 69 % času, CBR 802.11p
priemerne 0,34). Absolútne doručenie klesá na 0,6 až 0,7, výber podľa kvality však zostáva výrazne lepší
(+7,5 bodu PRR, +6,1 bodu uplink, vek informácie RSU 0,60 oproti 0,91 s, PIR p99 2,05 oproti 3,07 s). Beh
s 1000 vozidlami je len jeden, preto je bez intervalu.

Pri 1000 vozidlách bolo potrebné zjednodušiť model NR: obmedziť výpočet kanála na dvojice s útlmom do 120 dB,
zabúdať parametre kanála nepoužitých dvojíc a vypnúť rýchle úniky NR. Overenie na 140 vozidloch (seedy 201–203)
ukázalo, že zjednodušenia zvýšia absolútne PRR asi o 1 bod, rozdiel politík však zachovajú. Rozdiel
(QS − MIXS) − (Q − MIX) bol +0,0033 (−0,015; +0,022), p = 0,52.

Tabuľka 7.7 porovnáva s náhodným rozdelením bez skúšok. Porovnanie s referenciou, ktorá má rovnaké skúšky,
a podrobnejší priebeh podľa počtu vozidiel na dvoch mapách sú v kapitole 7.13.

## 7.8 Porovnanie s metódami z literatúry

Metódy KH [@khalid2024hybrid], LD [@mir2015qosrat] a DICART [@karoui2022dicart] boli implementované v tom istom
prostredí a beží na tých istých seedoch ako Q. Všetky používajú len informácie dostupné vozidlu.

- **KH** zachováva prahy z článku (125 a 250 m, okno 5 s). Limit oneskorenia je 100 ms ako pri Q (článok
  používa 20 ms pre svoju aplikáciu a odporúča nastaviť ho podľa aplikácie). Vetva „len Uu“ používa NR, pretože
  CAM cez LTE v našej architektúre dostane len RSU, nie susedné vozidlá.
- **LD** prechádza pri CBR 802.11p nad 0,3. Ako ukazovateľ záťaže sa používa obsadenosť kanála podľa ETSI
  [@etsi_ts102687] a prah 0,3 je hranica stavov Relaxed a Active, takže metóda nemá žiadny voľný parameter
  nastavený v prospech Q.
- **DICART (DCX)** posiela kontrolné správy (50 B) na oboch rozhraniach 2-krát za sekundu, meria nimi oneskorenie
  v prístupovej vrstve a kombinuje ho s voľnou kapacitou metódou TOPSIS. Váhy, okno a jeho prispôsobenie rýchlosti
  sú prevzaté z dizertácie [@karoui2021thesis]. Nominálna rýchlosť NR pre kritérium kapacity sa
  určuje z počtu blokov RB, MCS a numerológie podľa TS 38.214 [@3gpp_ts38214]: pre 20 MHz a MCS 14 vychádza
  32,4 Mbit/s oproti 6 Mbit/s pri 802.11p. Prvá implementácia používala namiesto samostatných kontrolných
  správ kópie CAM, čo DICART neoprávnene zvýhodnilo. Uvádzajú sa len výsledky opravenej verzie.

*Tabuľka 7.8: Mesto bez zón, seedy 201–205 (n = 5), PRR / CPM / uplink.*

| Politika | PRR | CPM | Uplink |
|---|---|---|---|
| KH (Khalid 2024) | 0,753 | 0,739 | 0,856 |
| LD (Mir 2015) | 0,857 | 0,778 | 0,923 |
| DCX (DICART 2022) | 0,871 | 0,863 | 0,940 |
| **Q** | **0,908** | 0,843 | **0,960** |
| **QT (Q + CPM-Q, odporúčané)** | **0,926** | 0,855 | **0,965** |
| Q + CPM-Q + offload | 0,930 | 0,873 | 0,968 |

Párovo: **Q − KH +0,155 (+0,138; +0,172)**, **Q − LD +0,051 (+0,044; +0,059)**, **Q − DCX +0,037 (+0,032;
+0,042)** pri CPM −0,020 a uplinku +0,020. Odporúčaná verzia QT je voči DICART lepšia
pri PRR o +0,055 a pri CPM mierne horšia (−0,008; −0,014 až −0,002). Kombinácia s DCC offload je voči DICART
lepšia pri PRR o +0,059 (+0,053; +0,064) a pri CPM rovnaká (+0,010; −0,002 až +0,022), offload však škodí
v scenároch so zónami (kapitola 7.4), preto ho práca neodporúča. Pri CPM teda DICART zostáva konkurencieschopný
a výhoda Q je pri CAM a uplinku.

**Prečo KH zaostáva.** V meste s budovami je 95. percentil vzdialenosti odosielateľov počutých cez PC5 takmer
vždy nad 125 m, takže strom pošle takmer všetky vozidlá (asi 99 %) na NR. Výsledok je podobný ako pri FN:
zahltené NR (obsadenosť asi 0,6) a PRR 0,753. Vzdialenosť počutých vozidiel opisuje dosah technológie, nie jej
spoľahlivosť pri danej záťaži. KH má aj najhoršiu spravodlivosť (99,5 % vozidiel pod 0,9, tabuľka 7.5).

**Prečo LD takmer neprepína.** Pri DCC a 6 Mbit/s je obsadenosť 802.11p v meste priemerne okolo 0,11, ďaleko pod
prahom 0,3. LD sa preto správa takmer ako FW. Straty 802.11p v meste nespôsobuje zahltenie, ale kanál, ktorý
ukazovateľ záťaže nevidí.

**Prečo DICART zaostáva pri CAM.** DICART hodnotí kapacitu a oneskorenie, nie straty. Technológia s voľným
kanálom a krátkym oneskorením vyjde ako ideálna, aj keď v danom mieste kvôli NLOS stráca. DICART má lepšie CPM
než základné Q, pretože jeho rozdelenie nechá viac CPM na 802.11p. Rovnaký efekt dosiahne rozšírenie CPM-Q.

V realistickom okolí s telefónmi, chodcami a kanceláriami (seedy 201–203) zostáva poradie rovnaké: Q − DCX
+0,035 (+0,031; +0,038), Q − KH +0,154, Q − LD +0,050, Q − MIX +0,0155 (+0,004; +0,027). Samotné okolie priame
technológie nezhoršilo (Q s okolím − Q bez neho −0,0004). Pôsobí cez záťaž LTE: PRB 0,64 a v 79 % času nad 0,6.
Vyžarovanie Wi-Fi 6E na limite EÚ dosiahlo na prijímačoch vozidiel najviac −113 dBm, hlboko pod šumom.

## 7.9 Publikované scenáre mesta Bologna

Vlastná mapa mohla mať vlastnosti, ktoré Q náhodou vyhovujú. Preto sa metóda overila aj na dvoch publikovaných
scenároch, Acosta a Pasubio [@bieker2015bologna], s realistickým okolím aj bez neho. Ide o skutočnú uličnú sieť
s nepravidelnými križovatkami, autobusmi a reálnymi programami semaforov. Vozidiel je viac (704 až 883 v behu)
a mobilnú sieť tvorí 9 buniek s odovzdávaním spojenia. Behy trvajú 60 s, štatistiky sa zbierajú od 20. s,
n = 3.

*Tabuľka 7.9: Scenáre Bologna, PRR. Zdroj: `xgregorm_logs/acosta*/`, `pasubio*/`.*

| Scenár | Q | MIX | LD | DCX | KH | Q − MIX | Q − DCX | Q − KH |
|---|---|---|---|---|---|---|---|---|
| Acosta | 0,853 | 0,809 | 0,800 | 0,683 | 0,561 | +0,044 (+0,030; +0,058) | +0,169 | +0,291 |
| Acosta + okolie | 0,853 | 0,820 | – | 0,685 | 0,558 | +0,033 (+0,025; +0,041) | +0,168 | +0,295 |
| Pasubio | 0,853 | 0,816 | 0,803 | 0,700 | 0,557 | +0,038 (+0,029; +0,046) | +0,153 | +0,296 |
| Pasubio + okolie | 0,856 | 0,817 | – | 0,702 | 0,557 | +0,039 (+0,025; +0,053) | +0,154 | +0,299 |

Na všetkých štyroch variantoch platí pri CAM aj uplinku rovnaké poradie: **Q > MIX ≈ LD > DCX > KH**. Zisk
voči MIX (+3,3 až +4,4 bodu PRR, uplink +2,9 až +3,9) je väčší než v meste bez zón (+1,8). Zodpovedá to závislosti
od hustoty z kapitoly 7.7, v Bologni je naraz v sieti asi 550 vozidiel. Voči LD je zisk +0,050 až +0,053 PRR. DICART zaostáva viac než
v meste. Na Acoste je Q lepšie aj pri CPM (Q − DCX +0,013, Q − LD +0,021). Voči MIX má základné Q horšie CPM
(−0,012 až −0,028), pretože bez rozšírenia CPM-Q ide CPM hlavnou technológiou. Konfigurácia QTR15 s CPM-Q je na scenároch
Bologna vyhodnotená voči MIXP v kapitole 7.13; CPM tam ostáva o 0,022 až 0,030 horšie. Samotné okolie výsledky takmer nemení. To je v súlade s mestom, kde okolie pôsobí len
cez LTE.

Pozor, MIX v tabuľke 7.9 nemá skúšky. Voči referencii s rovnakými skúškami (MIXP, kapitola 7.13) výber
pomáha na Acoste (+0,041) a v špičke na Pasubiu (+0,041), na Pasubiu mimo špičky nie.

## 7.10 Overenie v druhom simulátore

Aby sa vylúčilo, že výsledok je artefaktom modelov ns-3, rovnaký scenár (tá istá mapa, trasy a seedy SUMO)
bol implementovaný v OMNeT++ 6 s rámcom Veins 5.2 [@varga2008omnet; @sommer2011veins]. Veins nemá model NR-V2X,
preto vozidlo v OMNeT++ používa dve 802.11p rádiá na oddelených kanáloch a druhé zastupuje NR. Kanál je vlastná
implementácia mestského modelu TR 37.885 s budovami, tienením a Nakagamiho únikmi. Kvalitu, mapu a rozhodnutie
počíta **ten istý kód** jadra metódy ako v ns-3 (kapitola 5.6).

Najprv sa overila zhoda samotného 802.11p. Pri 140 vozidlách a mestskom kanáli bolo PRR do 100 m 0,936 v ns-3
a 0,929 v OMNeT++ a po vzdialenostiach sa zhodovalo do 1 bodu. Odhad kvality v autách vyšiel 0,9941 v ns-3 pri
skutočnosti 0,9939 a 0,9948 v OMNeT++ pri skutočnosti 0,9941.

*Tabuľka 7.10: Výber technológie v oboch simulátoroch, scenár C, seedy 1–3, PRR ns-3 / OMNeT++. Zdroj:
`xgregorm_logs/ratcmp/ratcmp_eval.txt`.*

| Politika | ns-3 | OMNeT++ |
|---|---|---|
| FW | 0,712 | 0,709 |
| MIX | 0,707 | 0,704 |
| Q | 0,859 | 0,845 |
| PM | 0,800 | 0,820 |
| PX | 0,863 | 0,848 |

Poradie politík je v oboch simulátoroch **rovnaké: PX > Q > PM > FW > MIX**. Rozdiel Q − MIX je +0,151 v ns-3
a +0,141 v OMNeT++, PX − Q +0,0046 a +0,0034, PM − Q −0,059 a −0,025 (všetky preukázané).
Rozdiel MIX − FW nie je preukázaný v žiadnom zo simulátorov. Výsledky teda nie sú vlastnosťou jedného
simulátora. Rovnaké rozhodovanie dáva rovnaký efekt aj pri inom modeli fyzickej vrstvy a inej druhej technológii.

## 7.11 Jednoduché pravidlá bez merania

*Tabuľka 7.11: Nápady 1–6 voči vlastnej referencii bez reaktívnej logiky a voči Q, mesto bez zón, seedy 201–205,
n = 5, Holmova korekcia cez varianty. Zdroj: `xgregorm_logs/idea1/`, `idea26/`.*

| Nápad | Referencia | PRR voči referencii | Voči Q (PRR) | Poznámka |
|---|---|---|---|---|
| 1 DCC offload 20 ms | FW | +0,053 (+0,043; +0,063) | +0,000 | bez merania a skúšok ako Q; v zónach škodí |
| 1 DCC offload 100 ms | FW | −0,002 (n. s.) | −0,055 | nesplnené |
| 2 výbava susedov | rovnaká zmes bez výberu | +0,097 až +0,142 | – | zmes výbavy, s Q neporovnateľné |
| 3 RSU na trase | RSU bez výberu | +0,017 až +0,018, uplink +0,16 až +0,19 | – | vek informácie RSU z 5–7 s na 0,4 s |
| 4 kópia blízko križovatky 100 m | FW | +0,063 | +0,010 | CPM ako FW (o 0,073 horšie než Q) |
| 5 geometria LOS/NLOS 100 m | FW | +0,038 | −0,015 | |
| 6 CAM cez NR, CPM cez 802.11p | FW | +0,101 (+0,095; +0,107) | **+0,048** | v zónach D CPM −0,122 voči Q |

Každé pravidlo okrem offloadu so 100 ms splnilo kritérium voči svojej referencii. Najväčší zisk bez zón dáva
pevné rozdelenie podľa typu správy (I6R: +0,048 PRR voči Q), pretože CAM a CPM sa nepreťahujú o rovnaký kanál.
V scenári so zónami sa však nevie prispôsobiť. PRR je tam rovnaké ako pri Q (+0,018, nepreukázané) a CPM
o 0,122 horšie. **Statické pravidlá sú dobré pri stálych podmienkach, reaktívny výber pri meniacich sa.** Pri
nekompatibilnej výbave (nápady 2 a 3) prináša voľba technológie jeden z najväčších ziskov v práci (+0,10 až +0,14 PRR), pretože
bez nej sa vozidlá s rozdielnou výbavou navzájom vôbec nepočujú. Pravidlá bez merania sa dajú kombinovať s Q.
Ich vstupy (výbava susedov a RSU, typ správy) sú od merania kvality nezávislé.

## 7.12 Vplyv realistických prvkov modelu

Výsledky výberu technológie závisia od toho, ako realisticky je modelovaná fyzická vrstva. Pôvodná konfigurácia
VaN3Twin používa pre 802.11p logaritmický model útlmu s exponentom 3 bez únikov a pre NR model 3GPP pre diaľnicu.
To vedie k ostrej hranici dosahu 802.11p okolo 130 až 145 m a k dosahu NR 400 až 450 m. Rozdiel tak pochádza
hlavne z modelu, nie z technológie. V takom prostredí je NR vždy lepšie a výber nemá o čom rozhodovať.

*Tabuľka 7.12: Doručenie podľa vzdialenosti v mestskom kanáli s budovami (30 vozidiel, každá CAM oboma
technológiami, bez rýchlych únikov a pri šumovom čísle NR 5 dB, teda pred doplnením ďalšieho šumu).*

| Spoj | 0–50 m | 50–100 | 100–150 | 150–200 | 200–250 | 250–300 | 300–350 |
|---|---|---|---|---|---|---|---|
| 802.11p, kanál autorov | 1,00 | 1,00 | 0,75 | 0 | – | – | – |
| 802.11p, mestský | 0,99 | 0,75 | 0,43 | 0,11 | 0,11 | 0,08 | 0,03 |
| NR, mestský | 0,93 | 0,93 | 0,86 | 0,60 | 0,48 | 0,28 | 0,17 |

V mestskom kanáli určujú doručenie budovy. Za rohom (NLOS) padá 802.11p už pod 100 m, kým s kanálom autorov
doručuje 100 % až do 100 m bez ohľadu na budovy. NR je odolnejšie, zblízka však stráca kvôli kolíziám náhodného výberu prostriedkov. Po doplnení
rýchlych únikov 802.11p, šumového čísla NR 9 dB a rušenia susedných buniek LTE kleslo doručenie ďalej
(napríklad 150–200 m z 0,59 na 0,37 pre prvú kópiu ktorejkoľvek technológie).

**Koexistencia.** Pri spoločnom pásme (802.11p celé v pásme NR) sa zhoršilo všetko: PRR pôvodného
adaptívneho pravidla kleslo pri 280 vozidlách z 0,903 na 0,890, doručenie CPM cez 802.11p z 0,68 na 0,62
a SPATEM cez 802.11p z 0,90 na 0,85. Obe merania záťaže začali vidieť aj druhú technológiu (CBR 802.11p 0,27 → 0,33,
SL-CBR NR 0,10 → 0,33). Tento výsledok je v súlade so zisteniami Bazziho a kol. [@bazzi2020coexistence].
Preto základná konfigurácia práce používa susedné kanály podľa plánu pásma.

**Riadenie zahltenia.** DCC mení správanie 802.11p zásadne. Pri 140 vozidlách, plnej záťaži správ
a pôvodnej rýchlosti 3 Mbit/s čakalo na bránu DCC už v stave Relaxed 67 % správ 802.11p a 25 % nahradila
novšia správa. Pri 6 Mbit/s v základnej konfigurácii sa hneď odoslala asi polovica správ. Oneskorenie 802.11p s čakaním
na bránu je preto desiatky milisekúnd, nie zlomky milisekundy ako v prázdnom kanáli. Práve preto metóda Q
počíta spoľahlivosť s rozpočtom oneskorenia. Technológia, ktorá správu doručí, ale neskoro, nie je spoľahlivá.

**Podpis.** Model podpisu zväčší CAM priemerne zo 118 na asi 250 B (digest 93 B, certifikát 242 B raz za
sekundu). Pri 280 vozidlách s CPM všetkých vozidiel tak obsadenosť 802.11p stúpla na priemerne 0,25 a 37 %
času bola nad hranicou 0,3. Bez podpisu a bez CPM je kanál takmer prázdny a výber technológie nemá čo zlepšiť.

## 7.13 Kontrola skúšok, adaptívna redundancia a prah záťaže

Kapitola 7.2 ukázala, že v ustálenom meste pochádza takmer celý zisk základného Q nad náhodným rozdelením z kópií CAM
v skúškach. Preto sa do porovnania doplnila referencia **MIXP**: náhodné rozdelenie 50/50 so skúškami s rovnakou
frekvenciou ako Q (0,5 Hz). MIXP posiela rovnako veľa kópií CAM druhou technológiou, ale nevyberá, takže rozdiel
voči MIXP je zisk samotného výberu. Všetky porovnania v tejto kapitole sú párové voči MIXP.

**Mesto bez zón, 140 vozidiel (seedy 201–205).** QT − MIXP pri PRR bez skúšok +0,027 (+0,022; +0,032) a QT − MIX
+0,026 (+0,023; +0,028). Rovnaký zisk vyjde aj pri rovnakom DCC offloade v oboch politikách (QTI1 − MIXPI1 +0,026,
bez skúšok +0,030). S výberom technológie pre CPM teda výber podľa kvality pomáha aj v ustálenom meste a nejde
o artefakt kópií. V zónach (seedy 1–5) je Q − MIXP +0,091 (A), +0,095 (C) a +0,046 (D) PRR, pri CPM +0,052 až
+0,109, takže ani tam zisk Q nevysvetľujú skúšky.

**Adaptívna redundancia (QTR15).** Rozšírenie `--q-red 0,15` pošle kópiu CAM aj druhou priamou technológiou, keď
je jej nameraná záťaž pod 0,15, teda keď kópia takmer nič nestojí. QTR15 = QT + toto rozšírenie.

*Tabuľka 7.13a: Redundancia a výber, mesto bez zón, 140 vozidiel, seedy 201–205 (n = 5). Zdroj:
`xgregorm_logs/qred/qred_eval.txt`, `qredmix/qredmix_eval.txt`.*

| Politika | PRR | CPM | Uplink | SPATEM |
|---|---|---|---|---|
| MIXP (50/50 + skúšky) | 0,902 | 0,851 | 0,962 | 0,876 |
| MIXPR15 (MIXP + rovnaká kópia, bez výberu) | 0,927 | 0,825 | 0,968 | 0,875 |
| QT | 0,926 | 0,855 | 0,965 | – |
| **QTR15** | **0,940** | **0,856** | **0,976** | 0,871 |
| ALL (každá CAM všetkými technológiami) | 0,945 | 0,739 | 0,998 | 0,759 |

QTR15 − MIXP: PRR **+0,038** (+0,030; +0,046), CPM +0,006 (+0,001; +0,010), uplink +0,014, SPATEM nepreukázane
−0,005. Zisk má dve časti. Samotná kópia bez výberu (MIXPR15 − MIXP) pridá PRR +0,024, ale zhorší CPM o 0,026,
pretože zaťaží kanál. Výber pri rovnakej kópii (QTR15 − MIXPR15) pridá PRR +0,014 (+0,008; +0,020) a CPM
**+0,031** (+0,020; +0,043), teda stratu CPM z kópie vráti. Voči ALL má QTR15 rovnaké PRR (−0,005, n. s.)
a o 0,117 lepšie CPM aj o 0,112 lepšie SPATEM, bez kópií cez LTE. Vyšší prah kópie (0,20) zlepší CAM o 0,008,
ale zhorší CPM o 0,010, preto ostáva 0,15.

**Zmes výbavy.** Pri flotile, v ktorej má 30 % vozidiel len 802.11p, 30 % len NR a 40 % obe technológie (seedy
201–205), spôsobuje straty hlavne nekompatibilita: CAM odchádza technológiou, ktorú sused nemá. Samotné Q tu
pomôže málo (+0,022 voči MIX). Rozšírenie `--q-cov` pošle kópiu druhou technológiou, keď vozidlo za posledných
1,5 s videlo suseda, ktorý má len tú druhú. Q s týmto rozšírením dosiahne +0,117 (+0,101; +0,134) PRR voči MIX,
teda 92 % zisku pravidla, ktoré vyberá podľa výbavy susedov (+0,127). Výbavu pritom zisťuje len z prijatých CAM.

**Prah záťaže.** Kľúčová otázka znie, kedy výber pomáha bez umelých zón. Odpoveď dáva séria s rastúcim počtom
vozidiel na dvoch mapách.

*Tabuľka 7.13b: Zisk výberu voči MIXP podľa počtu vozidiel, bez zón. Mapa 3 × 3: QTR15, 120 s, od 30 s, seedy
201–205. Mapa 5 × 5 (25 RSU, 9 buniek LTE): QFT (Q + rýchla reakcia + CPM-Q), 45 s, od 25 s, seedy 1–3,
pri 1000 vozidlách len seed 1. Zdroj: Denník, `xgregorm_logs/d210*`, `d245*`, `d280*`, `big500`, `big750`,
`big1000b`.*

| Mapa | Vozidlá | PRR výber / MIXP | PRR | CPM | Uplink | SPATEM |
|---|---|---|---|---|---|---|
| 3 × 3 | 140 | 0,940 / 0,902 | +0,038 (+0,030; +0,046) | +0,006 | +0,014 | −0,005 (n. s.) |
| 3 × 3 | 210 | 0,883 / 0,870 | +0,013 (−0,009; +0,035), n. s. | +0,001 (n. s.) | −0,001 (n. s.) | **−0,024** |
| 3 × 3 | 245 | 0,864 / 0,801 | **+0,064** (+0,043; +0,085) | +0,052 | +0,045 | +0,029 |
| 3 × 3 | 280 | 0,853 / 0,765 | **+0,088** (+0,079; +0,097) | +0,088 | +0,071 | +0,080 |
| 5 × 5 | 500 | 0,877 / 0,871 | +0,006 (−0,004; +0,016), n. s. | −0,012 (n. s.) | −0,003 | – |
| 5 × 5 | 750 | 0,773 / 0,720 | **+0,053** (+0,038; +0,068) | +0,026 | +0,032 | −0,016 (n. s.) |
| 5 × 5 | 1000 | 0,711 / 0,660 | +0,051 (n = 1) | +0,024 | +0,033 | −0,033 |

Pri 210 vozidlách a pri 500 vozidlách na väčšej mape výber nepomáha. Od 245 vozidiel na mape 3 × 3 a od 750 na
mape 5 × 5, keď sú kanály preťažené, je zisk preukázateľný a pri 245 a 280 vozidlách zlepšuje všetky štyri
metriky. Bez skúšok je zisk ešte väčší: 245 vozidiel +0,039 až +0,085 na jednotlivých seedoch, 280 vozidiel
priemerne +0,102, 750 vozidiel +0,059 až +0,071, 1000 vozidiel +0,068. Pri 140 vozidlách prináša zisk QTR15
hlavne kópia do málo vyťaženého kanála. Pri 210 vozidlách je kanál pre kópiu už často nad prahom, ale ešte nie
preťažený; toto vysvetlenie sa samostatne nemeralo. Na mape 5 × 5 pri 750 a 1000 vozidlách má výber o 0,016 až
0,033 horšie SPATEM, pretože QFT presúva časť CAM na 802.11p, kadiaľ idú aj SPATEM cestných jednotiek. Samotné Q
je pri 750 vozidlách lepšie než MIXP vo všetkých štyroch metrikách (PRR +0,028, CPM +0,013, uplink +0,020,
SPATEM +0,012).

**Bologna voči MIXP.** Na Acoste (883 vozidiel, seedy 1–3) je QTR15 − MIXP pri PRR +0,041 (+0,032; +0,049)
a pri uplinku +0,034, CPM o 0,022 horšie. V **špičke na Pasubiu** (981 vozidiel, scenár s vyššou hustotou)
QTR15 − MIXP pri PRR **+0,041** (+0,015; +0,067), p = 0,02, uplink +0,035, SPATEM +0,025 (p = 0,08), CPM
nepreukázane −0,006; bez skúšok +0,026 až +0,052 na jednotlivých seedoch. **Na Pasubiu mimo špičky (704 vozidiel)
výber nepomáha:** PRR +0,008 so skúškami a bez skúšok je QTR15 o 0,011 až 0,012 horšie, CPM −0,030. Výber
s DCC offloadom tam CAM zhorší (−0,023), hoci CPM zlepší (+0,071). Zisk Q voči MIX uvedený v kapitole 7.9 teda na
Pasubiu mimo špičky pochádza zo skúšok.

**Zhrnutie.** Výber technológie podľa nameranej kvality preukázateľne pomáha v realistických scenároch bez
umelých zhoršení vtedy, keď sú priame kanály vyťažené: na mape 3 × 3 od 245 vozidiel, na mape 5 × 5 od 750
vozidiel, na Acoste a v špičke na Pasubiu. Pri nižšej záťaži je rovnako dobrý ako náhodné rozdelenie so
skúškami. Výsledok nie je viazaný na jednu mapu ani na lokálne zóny, ale na záťaž kanálov.

# 8 Diskusia

## 8.1 Odpovede na výskumné otázky

**VO1: Zlepší výber podľa nameranej kvality doručenie oproti stavu bez reaktívnej logiky?** Áno, vo všetkých
skúmaných scenároch, s preukázateľným rozdielom. Veľkosť zisku závisí od toho, ako veľmi sa kvalita technológií
líši v priestore a čase. V ustálenom meste so 140 vozidlami sú obe technológie väčšinou dobré a zisk voči
náhodnému rozdeleniu je 1,8 až 2,1 bodu PRR. Takmer celý tento zisk však pochádza z kópií v skúškach: bez nich je +0,4 bodu a nie je preukázaný, s rýchlou reakciou a CPM-Q (QFT) +1,7 bodu a preukázaný (kapitola 7.2, 7.4). Voči jednej technológii je zisk 5 bodov (len 802.11p) a 16 bodov
(len NR). Pri lokálnych zhoršeniach príjmu stúpne zisk na 8 až 13 bodov. Pri hustej premávke (280 a 1000 vozidiel)
je 7,5 až 11,5 bodu a na publikovaných scenároch Bologna 3,3 až 4,4 bodu. Zlepšenie sa neobmedzuje na priemer.
Najviac sa zlepšia najhoršie vozidlá a čerstvosť informácie v križovatke, teda veličiny dôležité pre bezpečnosť.

Prísnejšia odpoveď vychádza z porovnania s náhodným rozdelením s rovnakými skúškami (MIXP, kapitola 7.13). Bez
umelých zón výber pomáha vtedy, keď sú priame kanály vyťažené: na mape 3 × 3 pri 245 vozidlách +6,4 bodu
a pri 280 vozidlách +8,8 bodu PRR, na mape 5 × 5 pri 750 a 1000 vozidlách +5,1 až +5,3 bodu, na Acoste a v špičke
na Pasubiu +4,1 bodu. Pri 245 a 280 vozidlách zlepší všetky štyri metriky. Pri 210 vozidlách, pri 500 vozidlách na
väčšej mape a na Pasubiu mimo špičky preukázateľný zisk nie je. V ustálenom meste so 140 vozidlami pridá QTR15
+3,8 bodu, z toho výber pri rovnakej kópii +1,4 bodu PRR a +3,1 bodu CPM.

**VO2: Je metóda lepšia než publikované metódy?** Áno. Na tých istých scenároch a seedoch prekonáva rozhodovací
strom Khalida a kol. o 15 až 30 bodov, výber podľa záťaže (Mir a kol.) o 5 bodov a DICART o 3,7 až 17 bodov PRR.
Rozšírená verzia je oproti DICART lepšia pri CAM a rovnaká pri CPM. Spoločné vysvetlenie je, že všetky tri metódy
rozhodujú podľa veličín, ktoré so spoľahlivosťou súvisia len nepriamo:

- vzdialenosť odosielateľov opisuje dosah, nie stratovosť,
- obsadenosť kanála v meste s DCC zostáva nízka, hoci straty spôsobujú budovy,
- kapacita a oneskorenie v prístupovej vrstve nevidia straty na rádiovom kanáli.

Q meria priamo to, o čo ide.

**VO3: Koľko prinesie predikcia?** Málo. Horná hranica pozerania dopredu je pri dokonalej znalosti budúcnosti len
+0,7 až +1,1 bodu PRR. Väčšina priestoru medzi reaktívnym výberom a dokonalou znalosťou pochádza z okamžitej
znalosti stavu, nie z výhľadu: z oneskorenia, s ktorým meranie zachytí zmenu, a z ceny skúšok. Preto rýchla
reakcia (QF) priniesla viac než ktorákoľvek predikcia (+1,4 až +1,8 bodu v zónach). Z prediktívnych metód bola
preukázateľne prínosná len predikcia z mapy s kontrolou čerstvosti (PX, +0,9 bodu pri stálych zónach). Mapa bez
kontroly a naučené stromy pri zmenách v čase škodili. Z toho vyplýva praktické poučenie pre návrh: **pri výbere
technológie pre správy V2V sa viac oplatí reagovať rýchlo a spoľahlivo na meranie než predpovedať**.

**VO4: Je metóda robustná?** Pri nastavení margin je necitlivá. Frekvencia skúšok a rozpočet oneskorenia majú
optimum blízko predvolených hodnôt. Metóda nepotrebuje synchronizované hodiny a funguje pri 70 aj 1000 vozidlách,
na vlastnej mape aj na publikovaných scenároch a s realistickým okolím. Rovnaké poradie politík dáva aj nezávislý
simulátor.

**Vyhodnotenie hypotéz z kapitoly 3.1.**

| Hypotéza | Výsledok | Doklad |
|---|---|---|
| H1 presnosť predikcie | **potvrdená**: mapa aj naučené modely majú menšiu chybu než persistencia | kap. 6.2, 6.3 |
| H2 načasovanie | **čiastočne**: mapa prepína pred vstupom do zóny častejšie (35 oproti 14 %), pri zmenách v čase to však neprevládne | kap. 7.3 |
| H3 prínos predikcie | **zamietnutá** pre mapu PM a naučené stromy GS, **potvrdená** pre PX len pri stálych zónach (+0,009) | kap. 7.3, 7.4, 6.3 |
| H4 kontrola bez zón | **potvrdená**: PM − Q −0,003, PX − Q −0,0009, oboje nepreukázané | kap. 7.3, 7.4 |
| H5 cena | **potvrdená**: 0,5 skúšky na vozidlo za s, záťaž LTE bez zmeny | kap. 7.6 |

Vopred stanovené kritérium úspechu vyžaduje aj nehoršie doručenie CPM. Základná metóda Q ho voči MIX v meste
bez zón (CPM −0,010) a na scenároch Bologna (−0,012 až −0,028) **nesplnila**, pretože CPM posiela hlavnou
technológiou. Rozšírenie CPM-Q (QT) kritérium splnilo: PRR +0,036 a CPM +0,002 (nepreukázané) voči MIX. Preto je
súčasťou odporúčanej konfigurácie. Na scenároch Bologna CPM-Q v konfigurácii QTR15 CPM nezachránilo, voči MIXP je o 0,022 (Acosta) a 0,030 (Pasubio) horšie. Kritérium splnila aj kombinácia QFT (PRR +0,029, CPM −0,003 nepreukázané voči MIX). Jej zisk voči MIX v ustálenom meste je preukázateľný aj bez skúšok (+1,7 bodu); pri QT je zisk voči MIX bez skúšok +2,6 bodu (+0,023; +0,028).

## 8.2 Vedecký a praktický prínos

1. **Nový rozhodovací vstup.** Podľa dostupnej literatúry ide o prvý výber technológie V2X, ktorý priamo odhaduje
   spoľahlivosť podľa definície 3GPP TS 22.186, zvlášť pre každú priamu technológiu. Robí to len z bežnej
   prevádzky CAM a 1 bajtu v existujúcom poli hlavičky, bez potvrdení a bez infraštruktúry.
2. **Pravidlo odolné voči hromadnému správaniu a rýchla reakcia.** Pravdepodobnostné prepínanie úmerné zisku
   má brániť oscilácii, ktorá sa pri deterministickom prahu (záloha LTE) v simulácii skutočne objavila. Rýchla
   reakcia na prudký pokles krátkeho okna dosahuje v scenároch A a C úroveň orákula s dokonalou okamžitou
   znalosťou a pritom prepína menej.
3. **Kvantifikácia limitu predikcie.** Práca orákulami určila hornú hranicu prínosu pozerania dopredu pre výber
   technológie a ukázala, že je malá. Ukázala aj, prečo mapa kvality bez kontroly čerstvosti a naučené modely
   v sieti zlyhajú, hoci mimo siete predikujú lepšie. Mapa po zmene zastaráva a predikcia zužuje rozdiely,
   na ktoré má rozhodnutie reagovať. Pre ďalší výskum predikcie QoS vo V2X je to dôležité negatívne zistenie.
4. **Férové a reprodukovateľné porovnanie.** Metódy z literatúry boli implementované v tom istom prostredí, na
   tých istých seedoch, s rovnakými informáciami a s opravou artefaktu, ktorý by jednu z nich neoprávnene
   zvýhodnil. Porovnanie je párové s intervalmi spoľahlivosti, kritériá boli stanovené pred behmi a výsledky sa
   overili na publikovaných scenároch a v druhom simulátore.
5. **Prah prínosu podľa záťaže.** Práca ukázala na dvoch mapách aj na publikovanom scenári, že prínos výberu
   technológie bez umelých zhoršení nastupuje pri určitej záťaži kanálov (mapa 3 × 3 medzi 210 a 245 vozidlami,
   mapa 5 × 5 medzi 500 a 750, Pasubio v špičke áno a mimo nej nie). Pod týmto prahom stačí pevné rozdelenie,
   nad ním výber podľa kvality zlepší všetky metriky. Kontrolná referencia s rovnakými skúškami oddeľuje zisk
   výberu od zisku redundancie.
6. **Simulačné prostredie.** Rozšírenie VaN3Twin o hybridný prepínač ciest pod GeoNetworking, mestský kanál
   s budovami pre 802.11p aj NR, koexistenciu bez zásahu do jadra ns-3, DCC a limit CR podľa ETSI, plnú záťaž
   správ, import publikovaných scenárov SUMO a opravy chýb, ktoré umožnili simulovať 1000 vozidiel s tromi
   technológiami. Jadro metódy je nezávislé od simulátora a prenositeľné do reálnej jednotky OBU.

Prakticky z výsledkov vyplýva, že vozidlo s dvoma priamymi rádiami by nemalo technológiu voliť pevne ani podľa
obsadenosti. Má ju voliť podľa toho, ako mu technológie aktuálne doručujú správy od susedov, a reagovať rýchlo na
prudký pokles. Ak je k dispozícii mapa kvality, má ju použiť len vtedy, keď súhlasí s vlastným meraním.

## 8.3 Obmedzenia a hrozby platnosti

- **Simulácia namiesto merania.** Všetky výsledky pochádzajú zo simulácie. Mestský kanál 3GPP a model budov sú
  štandardné, ale zjednodušené. Napríklad odrazy sa modelujú len štatisticky. VaN3Twin umožňuje ray tracing
  [@pegurri2026van3twin], ktorý v práci použitý nebol, pretože pri stovkách vozidiel by bol výpočtovo príliš
  náročný.
- **Zóny sú kontrolovaný experiment.** Strata 70 % v kruhu s polomerom 150 m nie je fyzikálny model. Slúži na
  overenie reakcie na lokálne zhoršenie so známou polohou a časom. Výsledky bez zón a na scenároch Bologna sú
  od tohto predpokladu nezávislé.
- **NR režim 2 bez sensingu.** Konfigurácia VaN3Twin používa NR-V2X s náhodným výberom prostriedkov. Výber so
  sensingom, ktorý predpokladá Release 16, bol v 5G-LENA pri desiatkach vozidiel výpočtovo nepoužiteľný. NR
  má preto viac kolízií, než by malo pri sensingu. Výber podľa kvality túto vlastnosť nameria a zohľadní, mení
  sa však absolútna úroveň NR.
- **Symetria kanála.** Metóda predpokladá, že kvalita príjmu od susedov odráža kvalitu doručenia k nim.
  Pri asymetrickom rušení (napríklad zdroj rušenia pri jednom vozidle) je odhad skreslený. V zónach, kde je
  zhoršenie práve pri prijímači, to metóde nebránilo.
- **Neštandardné pole.** Poradové číslo a značka technológie v poli Reserved hlavičky GeoNetworking sú rozšírením
  normy. Pri nasadení by sa museli normalizovať.
- **Zjednodušenia vstupov.** Poloha suseda (či je do 100 m) sa v simulácii berie zo SUMO v okamihu príjmu,
  nie z dekódovanej CAM. Rozdiel je najviac v rádoch metrov.
- **Počet opakovaní.** Najväčšie scenáre majú len 1 (1000 vozidiel) alebo 3 (Bologna) seedy. Intervaly sú preto
  širšie a pri 1000 vozidlách chýbajú. Smer výsledku je však vo všetkých konzistentný s menšími scenármi
  s 5 až 10 seedmi.
- **Mobilná sieť.** LTE slúži len ako cesta k infraštruktúre. Vyťaženie PRB bunky (okolo 0,5 pri asi
  2 Mbit/s v 10 MHz) sa javí vysoké, pravdepodobne preto, že plánovač prideľuje viac blokov, než zariadenie
  potrebuje. Príčina sa neoverovala, PRB preto slúži len na porovnanie politík medzi sebou. Výber medzi priamou komunikáciou a 5G Uu pre
  komunikáciu medzi vozidlami nebol predmetom práce.
- **Kombinované rozšírenia.** Kombinácia Q + QF + CPM-Q (QFT) bola vyhodnotená až dodatočne (kapitola 7.4). Rozšírenia sa v nej nesčítajú a príčina sa neoverovala. Pri 500 až 1000 vozidlách na mape 5 × 5 bola QFT vyhodnotená voči MIXP (kapitola 7.13), na scenároch Bologna sa nemerala.
- **Skúšky a metrika „aspoň jednou kópiou“.** Hlavná metrika počíta CAM ako doručenú, ak prišla aspoň jednou technológiou. Q posiela asi 15 % CAM ako skúšky oboma technológiami, MIX žiadne. Doplnkové meranie PRR bez skúšok (kapitola 7.2) ukázalo, že skúšky zvyšujú PRR pri Q o 1,4 bodu bez zón a o 2,0 až 2,2 bodu v zónach. To je viac než pôvodný hrubý odhad (najviac 0,8 bodu). V ustálenom meste preto samotné Q bez skúšok nie je preukázateľne lepšie než MIX, v zónach ostáva zisk 5,5 až 11 bodov. Staršie série (hustota v kapitole 7.7, Bologna v kapitole 7.9, metódy z literatúry) tento výpis nemajú a ich zisky Q obsahujú aj príspevok skúšok. Kľúčové porovnania sa preto zopakovali voči MIXP s rovnakými skúškami a s meraním PRR bez skúšok (kapitola 7.13). Bez skúšok je zisk pri 280 vozidlách +0,102, na Acoste +0,013 až +0,023 a v špičke na Pasubiu +0,026 až +0,052 podľa seedu. Na Pasubiu mimo špičky je QTR15 bez skúšok o 0,011 až 0,012 horšie.
- **Odhad SL-CBR.** Obsadenosť NR sa v 5G-LENA nedá zmerať podľa TS 38.215. Odhaduje sa z dekódovaných PSCCH,
  teda zdola. Týka sa to rovnako Q (podmienka nezahltenia), LD a DICART (voľná kapacita).
- **T_off pre dlhé rámce.** Norma TS 102 687 uvádza T_off len pre rámce do 1 ms. Pre dlhšie rámce (podpísané
  SPATEM a CPM) sa T_off škáluje úmerne dĺžke rámca, aby sa zachoval podiel času vysielania. Ide o vlastný
  predpoklad, ktorý ovplyvňuje najmä doručenie SPATEM a CPM cez 802.11p.
- **Pravdepodobnostné prepínanie nebolo oddelene overené.** Neexistuje beh Q s deterministickým prepnutím,
  takže príspevok losovania k výsledku nie je zmeraný. QF prepína deterministicky a neškodí, čo naznačuje, že pri
  silnom signále losovanie potrebné nie je. Stádové správanie bolo pozorované len pri pravidle zálohy LTE.
- **Malý počet seedov a t-interval.** Pri n = 3 až 5 je predpoklad normality rozdielov ťažko overiteľný.
  Hlavné rozdiely však majú intervaly ďaleko od nuly a ich smer je rovnaký naprieč sadami seedov, scenármi aj
  simulátormi.

# 9 Záver

Práca sa zaoberala výberom rádiovej prístupovej technológie pre správy V2X vo vozidle, ktoré má rozhrania
ITS-G5 (802.11p), NR-V2X (PC5) a LTE. Navrhla metódu, ktorá rozhoduje podľa **priamo nameranej spoľahlivosti
doručenia**, teda podielu správ od susedov doručených každou technológiou v rozpočte 100 ms. Meranie umožňuje
jeden bajt s poradovým číslom a značkou technológie v rezervovanom poli hlavičky GeoNetworking. Rozhodnutie je
pravdepodobnostné s hysteréziou, aby sa vozidlá nepresúvali hromadne. Metódu dopĺňa rýchla reakcia na prudký pokles
kvality, výber technológie pre správy CPM a predikcia z mapy kvality s kontrolou čerstvosti.

Na vyhodnotenie vzniklo simulačné prostredie postavené na ns-3, SUMO a VaN3Twin s mestským kanálom 3GPP
a budovami, koexistenciou 802.11p a NR, riadením zahltenia podľa ETSI, podpismi a plnou záťažou správ CAM, CPM,
SPATEM a MAPEM. Metóda sa porovnala so stavom bez reaktívnej logiky, s tromi metódami z literatúry
a s nerealizovateľnými orákulami. Testovalo sa na vlastnej mape, pri hustote 70 až 1000 vozidiel, na dvoch
publikovaných scenároch mesta Bologna a v druhom simulátore.

Hlavné zistenia:

1. Výber podľa nameranej kvality preukázateľne zlepšuje doručenie CAM vo všetkých scenároch. Pri lokálnych
   zhoršeniach a hustej premávke zlepšuje aj uplink k infraštruktúre, vek informácie a spravodlivosť medzi
   vozidlami. Zisk rastie s nerovnorodosťou prostredia a s hustotou:
   od +1,8 bodu v ustálenom meste (tam však takmer celý z kópií v skúškach, bez nich +0,4 bodu a nepreukázane) po +13 bodov pri lokálnych zhoršeniach a +11,5 bodu pri hustej premávke.
2. Metóda prekonáva publikované metódy, ktoré rozhodujú podľa nepriamych ukazovateľov (Khalid a kol. 2024,
   Mir a kol. 2015, DICART 2022), na vlastnej mape aj na scenároch Bologna.
3. Predikcia kvality má malú hornú hranicu prínosu (do +1,1 bodu). Mapa bez kontroly a naučené modely pri zmenách
   škodia. Rýchla reakcia na meranie prináša viac než predikcia a v dvoch z troch scenárov so zónami dosahuje úroveň
   dokonalej okamžitej znalosti.
4. Voči náhodnému rozdeleniu s rovnakými skúškami pomáha výber bez umelých zón vtedy, keď sú priame kanály
   vyťažené: od 245 vozidiel na mape 3 × 3 (+6,4 až +8,8 bodu, lepšie všetky štyri metriky), od 750 vozidiel na
   mape 5 × 5 (+5,1 až +5,3 bodu), na Acoste a v špičke na Pasubiu (+4,1 bodu). Pri nižšej záťaži je rovnako
   dobrý ako pevné rozdelenie. Adaptívna redundancia (kópia do takmer voľného kanála) a kópia pre susedov s inou
   výbavou zvyšujú zisk ďalej bez zahltenia CPM.
5. Metóda je jednoduchá, lacná na výpočet, nepotrebuje infraštruktúru ani synchronizované hodiny a jej jadro je
   nezávislé od simulátora.

**Ďalšia práca.** Najdôležitejším krokom je overenie na reálnych jednotkách s dvoma rádiami, napríklad na
experimentálnom zariadení podobnom tomu, ktoré použili Khalid a kol. [@khalid2024hybrid]. Ďalej by bolo vhodné:

- normalizovať značku poradového čísla a technológie (napríklad ako rozšírenie CAM),
- spresniť prah záťaže (viac seedov pri 1000 vozidlách, ďalšie hustoty na Bologni) a overiť, prečo pri 210
  vozidlách nepomáha ani kópia,
- zopakovať porovnanie s ray tracingom VaN3Twin a s NR so sensingom,
- doplniť výber medzi priamou komunikáciou a 5G Uu pre služby s dlhším rozpočtom oneskorenia,
- rozšíriť meranie kvality na ďalšie typy správ (VAM, DENM).

# Literatúra

Zoznam literatúry je v súbore `xgregorm_literatura.bib` (BibTeX). V texte sa na ňu odkazuje kľúčmi v tvare
`[@kľúč]`. Pri prevode do LaTeX šablóny sa citácie nahradia príkazom `\cite{kľúč}` a zoznam sa vygeneruje
z BibTeX súboru.

# Príloha A: Implementácia

*Tabuľka A.1: Hlavné súčasti vlastnej implementácie.*

| Súčasť | Súbor | Opis |
|---|---|---|
| jadro metódy | `src/automotive/model/Applications/xgregorm-qos-core.h` | C++17 bez závislosti od simulátora: záznam CAM, uzavretie, chýbajúce poradové čísla, zabúdanie, relatívne oneskorenie, rozhodnutie Q, QF, PX |
| klient vozidla | `trafficManagerClient80211p.cc/.h` | volanie jadra, skúšky, CPM-Q, porovnávacie metódy KH, LD, DICART, bandit, stromy |
| prepínač ciest | `xgregorm-hybrid-socket.h` | soket pod GeoNetworking, značkovanie, DCC 802.11p, limit CR pre NR, výpadky technológií |
| scenár ns-3 | `src/automotive/examples/xgregorm-hybrid.cc` | hybridná sieť, mestský kanál a budovy, koexistencia, pozadie SPATEM/MAPEM/CPM, telefóny a okolie, merania |
| merania | `xgregorm-stats.h` | skutočné PRR, uplink, vek informácie, PRR po vozidlách, informácia v križovatke, záťaž technológií |
| naučené stromy | `xgregorm-gbm.h`, `xgregorm_gbm_export.py` | vyhodnotenie stromov GBM vo vozidle |
| generátor scenárov | `xgregorm_gen_scenario.py` | mapy, budovy, RSU, spustenie a súhrn behu |
| import scenárov | `xgregorm_import_scenario.py` | prehranie publikovaného scenára SUMO do zvoleného času |
| OMNeT++ | `xgregorm_omnet/` | aplikácia CAM s dvoma rádiami, mestský kanál, porovnávací skript |
| vyhodnotenie | `xgregorm_pair.py`, `xgregorm_eval.py`, `xgregorm_gap_eval.py`, `xgregorm_car_eval.py` | párové porovnanie, podiel dosiahnuteľného zisku, metriky po vozidlách |
| spúšťač sérií | `xgregorm_logs/xgregorm_series.py` | spúšťanie sérií podľa JSON, pokračovanie po prerušení |

# Príloha B: Prehľad politík

| Kód | Politika |
|---|---|
| FW / FN | len 802.11p / len NR-V2X |
| MIX | náhodne 50/50, bez zmeny |
| ALL | každá CAM všetkými technológiami |
| **Q** | výber podľa nameranej kvality (navrhovaná metóda) |
| **QF** | Q + rýchla reakcia na prudký pokles |
| **QT** | Q + CPM podľa kvality |
| **PX** | Q + predikcia z mapy s kontrolou čerstvosti |
| PM | predikcia z mapy bez kontroly |
| GS | predikcia naučenými stromami GBM |
| B, B2 | kontextový bandit, s obmedzenými / plnými skúškami |
| O0, O3, O8 | orákulum s dokonalou znalosťou zón, výhľad 0 / 3 / 8 s |
| KH | Khalid a kol. 2024, rozhodovací strom |
| LD | Mir a kol. 2015, podľa záťaže kanála |
| DCX | DICART, Karoui a kol. 2022, TOPSIS s kontrolnými správami |
| I1–I6 | jednoduché pravidlá bez merania (kapitola 6.6) |

# Príloha C: Parametre základnej konfigurácie

| Parameter | Hodnota |
|---|---|
| mapa | city-center, 9 križovatiek so semaforom, 3 pruhy, 9 RSU |
| vozidlá | 140 (citlivosť 70, 280, 1000) |
| dĺžka behu / meranie od | 120 s / 30 s |
| 802.11p | 5900 MHz, 10 MHz, 6 Mbit/s, 23 dBm, prah −88 dBm, Nakagami |
| NR-V2X | 5885 MHz, 20 MHz, režim 2, 23 dBm, MCS 14, šumové číslo 9 dB |
| LTE | 1 bunka, 10 MHz (50 PRB), UMa, UE 23 dBm |
| kanál | 3GPP TR 37.885 V2V Urban s budovami, obnova stavu 100 ms; LTE TR 38.901 UMa |
| správy | CAM (EN 302 637-2), CPM 100 % vozidiel, SPATEM 10 Hz, MAPEM 1 Hz, podpis (model veľkosti) |
| riadenie zahltenia | DCC reaktívne (TS 102 687), limit CR (TS 103 574) |
| koexistencia | áno, ACLR 30 dB, CCA podľa energie −65 dBm |
| telefóny | 50 % vozidiel, 20 kbit/s |
| Q | rozpočet 100 ms, uzavretie 200 ms, τ = 2 s, margin 0,05, perióda 1 s, pravdepodobnosť zisk/0,4, skúšky 0,5 Hz, prah zahltenia 0,3 |
| QF | krátke okno 0,5 s, pokles 0,15, aspoň 5 CAM, kontrola 100 ms |
| PX | bunky 20 × 20 m, τ mapy 30 s, horizont 1–3 s, tolerancia súhlasu 0,15 |
