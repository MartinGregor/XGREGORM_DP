#!/usr/bin/env python3
# xgregorm 2026-11-30: komu vyber technologie pomaha (PRR po autach) a ci auta v krizovatke o sebe vedia vcas.
#   python3 xgregorm_car_eval.py dir seeds NAME1 NAME2 ...   (napr. xgregorm_logs/ext 201-203 XFW XMIX XQ XKH)
#   PRR po autach z XGREGORM-PRRCAR (S = odosielatel: podiel susedov do 100 m, ktori jeho CAM dostali; R = prijimac),
#   len auta s >= 50 ocakavanymi prijmami. Krizovatky z XGREGORM-XAWARE (dvojice na kolmych ramenach 10-70 m od stredu).
import sys, os, re, math, statistics as st
sys.path.insert(0, '.')
import xgregorm_eval as e
T = {2: 12.706, 3: 4.303, 4: 3.182, 5: 2.776, 6: 2.571, 7: 2.447, 8: 2.365, 9: 2.306, 10: 2.262}
d, rng, names = sys.argv[1], sys.argv[2], sys.argv[3:]
lo, hi = map(int, rng.split("-"))
seeds = range(lo, hi + 1)


def pct(v, q):
    v = sorted(v)
    return v[min(len(v) - 1, int(q * len(v)))]


def load(n, s):
    f = f"{d}/{n}_s{s}.log"
    if not os.path.isfile(f):
        return None
    t = open(f, errors="replace").read()
    if "\nXGREGORM-V2V," not in t or "XGREGORM-XAWARE" not in t:
        return None
    out = {}
    for k in "SR":
        m = re.search(rf"^XGREGORM-PRRCAR,{k},(.*)$", t, re.M)
        v = []
        for it in m.group(1).split(";"):
            if it:
                _, ex, rx = it.split(":")
                if int(ex) >= 50:
                    v.append(int(rx) / int(ex))
        out[k] = v
    m = re.search(r"^XGREGORM-XAWARE,N:(\d+),LE03:(\d+),LE05:(\d+),LE10:(\d+),NEVER:(\d+)", t, re.M)
    n = int(m.group(1)) or 1
    out["x03"], out["x05"], out["x10"], out["xnever"] = (int(m.group(i)) / n for i in (2, 3, 4, 5))
    for k in "SR":
        v = out[k]
        out[k + "p5"], out[k + "p10"], out[k + "p25"], out[k + "p50"] = (pct(v, q) for q in (0.05, 0.10, 0.25, 0.5))
        out[k + "lt08"] = sum(x < 0.8 for x in v) / len(v)
        out[k + "lt09"] = sum(x < 0.9 for x in v) / len(v)
    return out


R = {n: {s: load(n, s) for s in seeds} for n in names}
ss = [s for s in seeds if all(R[n][s] for n in names)]
print(f"{d}, seedy {ss}")
M = ["Sp5", "Sp10", "Sp25", "Sp50", "Slt08", "Slt09", "Rp5", "Rp10", "Rlt09", "x03", "x05", "x10", "xnever"]
print("name   " + " ".join(f"{m:>7}" for m in M))
for n in names:
    print(f"{n:6} " + " ".join(f"{st.mean(R[n][s][m] for s in ss):7.4f}" for m in M))
if len(ss) >= 2:
    print("parovo, 95 % interval")
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            for m in ("Sp5", "Sp10", "Slt09", "x05", "x10"):
                dd = [R[a][s][m] - R[b][s][m] for s in ss]
                md, sd = st.mean(dd), st.stdev(dd)
                h = T[len(dd)] * sd / math.sqrt(len(dd))
                print(f"  {a:>6} - {b:<6} {m:6} {md:+.4f} ({md - h:+.4f}, {md + h:+.4f})")
