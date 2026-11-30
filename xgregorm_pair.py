#!/usr/bin/env python3
# xgregorm 2026-11-30: vseobecne parove porovnanie dvoch konfiguracii (rozne priecinky) na spolocnych seedoch.
#   python3 xgregorm_pair.py "A=dir/A" "B=dir/B" seeds  [metriky]
#   seeds napr. 1-5 alebo 201-205; vystup: priemery a A-B s 95 % intervalom (t), p-hodnota, po seedoch
import sys, os, math, statistics as st
sys.path.insert(0, '.')
import xgregorm_eval as e
T = {2: 12.706, 3: 4.303, 4: 3.182, 5: 2.776, 6: 2.571, 7: 2.447, 8: 2.365, 9: 2.306, 10: 2.262}


def runs(spec, seeds):
    p = spec.split("=", 1)[1]
    out = {}
    for s in seeds:
        f = f"{p}_s{s}.log"
        if os.path.isfile(f):
            r = e.parse(f)
            if r.get('done'):
                out[s] = r
    return out


def pair(a, b, seeds, mets=("prr", "cpm_all", "ul", "spat_all", "moves_cm")):
    A, B = runs(a, seeds), runs(b, seeds)
    ss = sorted(set(A) & set(B))
    na, nb = a.split("=")[0], b.split("=")[0]
    if len(ss) < 2:
        print(f"{na} - {nb}: malo seedov ({len(ss)})")
        return
    for c in mets:
        d = [A[s][c] - B[s][c] for s in ss if A[s].get(c) is not None and B[s].get(c) is not None]
        if len(d) < 2:
            continue
        md, sd = st.mean(d), st.stdev(d)
        h = T[len(d)] * sd / math.sqrt(len(d))
        print(f"{na:>6} - {nb:<6} {c:8} {st.mean(A[s][c] for s in ss):.4f} / {st.mean(B[s][c] for s in ss):.4f}  "
              f"{md:+.4f} ({md - h:+.4f}, {md + h:+.4f}) p={e.pval(md, sd, len(d)):.3f} n={len(d)}")


if __name__ == "__main__":
    lo, hi = map(int, sys.argv[3].split("-"))
    pair(sys.argv[1], sys.argv[2], range(lo, hi + 1), tuple(sys.argv[4:]) or ("prr", "cpm_all", "ul", "spat_all", "moves_cm"))
