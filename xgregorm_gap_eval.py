#!/usr/bin/env python3
# xgregorm 2026-11-30: aky podiel dosiahnutelneho zisku politika ziska.
#   podiel = (P - MIX) / (O3 - MIX), O3 = nerealizovatelna referencia (presna znalost zon + vyhlad 3 s, bez skusok),
#   MIX = 50/50 bez reaktivnej logiky. Pomer priemerov, 95 % interval parovym bootstrapom cez seedy (10 000 opakovani).
#   Aj voci O0 (presna znalost bez vyhladu). Spustit z ns-3-dev; vystup xgregorm_logs/gap_eval.txt
import sys, os, random, statistics as st
sys.path.insert(0, '.')
import xgregorm_eval as e

F1, F2, PX = "xgregorm_logs/final1/", "xgregorm_logs/final2/", "xgregorm_logs/px/"
random.seed(1)


def load(d, n, seeds):
    out = {}
    for s in seeds:
        p = f"{d}{n}_s{s}.log"
        if os.path.isfile(p):
            r = e.parse(p)
            if r.get('done'):
                out[s] = r
    return out


def ratio(P, M, O, c):
    seeds = sorted(set(P) & set(M) & set(O))
    if len(seeds) < 3:
        return None
    a = [P[s][c] - M[s][c] for s in seeds]
    b = [O[s][c] - M[s][c] for s in seeds]
    r0 = st.mean(a) / st.mean(b)
    bs = []
    for _ in range(10000):
        idx = [random.randrange(len(seeds)) for _ in seeds]
        mb = st.mean(b[i] for i in idx)
        if abs(mb) > 1e-9:
            bs.append(st.mean(a[i] for i in idx) / mb)
    bs.sort()
    return r0, bs[int(0.025 * len(bs))], bs[int(0.975 * len(bs))], len(seeds), st.mean(a), st.mean(b)


seeds = range(1, 11)
for sc in "ACD":
    M, O3, O0 = load(F1, sc + "MIX", seeds), load(F2, sc + "O3", seeds), load(F2, sc + "O0", seeds)
    pols = [("Q", load(F1, sc + "Q", seeds)), ("PM", load(F1, sc + "PM", seeds)), ("PX", load(PX, sc + "PX", seeds))]
    if sc == "D":
        pols.append(("GS", load(F2, "DGS", seeds)))
    for c in ("prr", "cpm_all", "ul"):
        for ref, O in (("O3", O3), ("O0", O0)):
            for name, P in pols:
                r = ratio(P, M, O, c)
                if r:
                    print(f"{sc} {c:8} {name:3} voci {ref}: podiel {r[0]*100:5.1f} % (95 % {r[1]*100:5.1f} .. {r[2]*100:5.1f} %), n={r[3]}, "
                          f"zisk {r[4]:+.4f} z {r[5]:+.4f}")
