#!/usr/bin/env python3
# xgregorm 2026-11-30: vyber technologie v ns-3 (seria ratcmp) a v OMNeT++ (xgregorm_omnet/run_RAT_C_s*), ten isty scenar
# SUMO (city-center 140 aut, zony C, seedy 1-3). Porovnava sa poradie politik a parove rozdiely v kazdom simulatore.
import sys, os, re, math, statistics as st
sys.path.insert(0, '.')
import xgregorm_eval as e
T = {2: 12.706, 3: 4.303}
P = ["FW", "MIX", "Q", "PM", "PX"]
S = [1, 2, 3]
ns, om = {}, {}
for p in P:
    for s in S:
        f = f"xgregorm_logs/ratcmp/R{p}_s{s}.log"
        if os.path.isfile(f) and e.parse(f).get('done'):
            ns[(p, s)] = e.parse(f)['prr']
        f = f"xgregorm_omnet/run_RAT_C_s{s}/{p}.log"
        if os.path.isfile(f):
            m = re.search(r"^XGREGORM-V2V,EXP:(\d+),RX:(\d+)", open(f, errors="replace").read(), re.M)
            if m and int(m.group(1)):
                om[(p, s)] = int(m.group(2)) / int(m.group(1))


def ci(d):
    md, sd = st.mean(d), st.stdev(d)
    h = T[len(d)] * sd / math.sqrt(len(d))
    return f"{md:+.4f} ({md - h:+.4f}, {md + h:+.4f})"


print("PRR (priemer seedov 1-3)       ns-3     OMNeT++")
for p in P:
    a = [ns[(p, s)] for s in S if (p, s) in ns]
    b = [om[(p, s)] for s in S if (p, s) in om]
    print(f"  {p:4} {st.mean(a) if a else float('nan'):24.4f} {st.mean(b) if b else float('nan'):10.4f}")
for name, D in (("ns-3", ns), ("OMNeT++", om)):
    r = sorted(P, key=lambda p: -st.mean(D[(p, s)] for s in S))
    print(f"poradie {name}: " + " > ".join(r))
print("parove rozdiely PRR, 95 % interval, n = 3:      ns-3                          OMNeT++")
for a, b in (("Q", "MIX"), ("Q", "FW"), ("PX", "Q"), ("PM", "Q"), ("PX", "PM"), ("MIX", "FW")):
    d1 = [ns[(a, s)] - ns[(b, s)] for s in S]
    d2 = [om[(a, s)] - om[(b, s)] for s in S]
    print(f"  {a:>3} - {b:<4} {ci(d1):30} {ci(d2)}")
