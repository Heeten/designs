#!/usr/bin/env python3
"""Render webcam_stand.scad parts with OpenSCAD and check their sizes."""
import os, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SCAD = os.path.join(HERE, "..", "webcam_stand.scad")
TOL = 0.3
STUD_LEN = 4.5
INNER_LEN = 145   # reaches 200 with 35 mm still in the tube; bottom clears the base at 150
failures = []


def render(part, **defs):
    """Return (bbox, facet_count) for a part; record a failure on warnings."""
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "p.stl")
        args = ["openscad", "--export-format", "asciistl", "-o", out, "-D", f'part="{part}"']
        for k, v in defs.items():
            args += ["-D", f"{k}={str(v).lower() if isinstance(v, bool) else v}"]
        args.append(SCAD)
        r = subprocess.run(args, capture_output=True, text=True)
        label = f"{part} {defs}"
        if r.returncode != 0 or not os.path.exists(out):
            return None, 0, label, r.stderr
        if "WARNING" in r.stderr or "ERROR" in r.stderr:
            failures.append(f"{label}: openscad warned:\n{r.stderr}")
        lo, hi, n = [1e9] * 3, [-1e9] * 3, 0
        for line in open(out):
            line = line.split()
            if line[:1] == ["vertex"]:
                v = list(map(float, line[1:4]))
                lo = [min(a, b) for a, b in zip(lo, v)]
                hi = [max(a, b) for a, b in zip(hi, v)]
            elif line[:1] == ["facet"]:
                n += 1
        return (lo, hi), n, label, r.stderr


def check(cond, msg):
    if not cond:
        failures.append(msg)


def near(a, b):
    return abs(a - b) <= TOL


def span(bb, i):
    return bb[1][i] - bb[0][i]


# Base + outer post + cable clip
bb, n, label, err = render("base")
if bb is None:
    failures.append(f"base did not render: {err}")
else:
    check(near(span(bb, 0), 90), f"base x span {span(bb,0):.2f} != 90")
    check(bb[0][1] < -45 + TOL and bb[1][1] > 45 - TOL, f"base y range {bb[0][1]:.2f}..{bb[1][1]:.2f}")
    check(near(bb[0][2], 0) and near(bb[1][2], 90), f"base z {bb[0][2]:.2f}..{bb[1][2]:.2f} != 0..90")
    # the clip is the only thing on the back of the post above the base
    bbc, n, label, err = render("clip")
    if bbc is None:
        failures.append(f"clip did not render: {err}")
    else:
        check(bbc[0][1] < -8, f"clip does not stick out behind the post (y min {bbc[0][1]:.2f})")
        check(bbc[1][1] <= -8 + TOL, f"clip reaches the front of the post (y max {bbc[1][1]:.2f})")
        # must start on the base top so it prints without supports
        check(near(bbc[0][2], 4), f"clip starts at z {bbc[0][2]:.2f}, not on the base top (4)")
        check(bbc[1][2] >= 20 and bbc[1][2] <= 30 + TOL, f"clip top {bbc[1][2]:.2f} not within 20..30")

# Inner post (with stud once Task 2 adds it)
bb, n, label, err = render("inner")
if bb is None:
    failures.append(f"inner did not render: {err}")
else:
    check(near(span(bb, 0), 11.6) and near(span(bb, 1), 11.6), f"inner xy {span(bb,0):.2f}x{span(bb,1):.2f} != 11.6")
    check(near(span(bb, 2), INNER_LEN + STUD_LEN), f"inner z span {span(bb,2):.2f} != {INNER_LEN + STUD_LEN}")

bb, n, label, err = render("stud")
if bb is None:
    failures.append(f"stud did not render: {err}")
else:
    # 6.0 major so the sinusoidal flanks clear a 1/4-20 UNC-2B nut
    check(span(bb, 0) <= 6.0 + 0.05 and span(bb, 1) <= 6.0 + 0.05, f"stud wider than 6.0: {span(bb,0):.2f}")
    check(near(span(bb, 2), STUD_LEN), f"stud length {span(bb,2):.2f} != {STUD_LEN}")

# Pin
bb, n, label, err = render("pin")
if bb is None:
    failures.append(f"pin did not render: {err}")
else:
    spans = sorted(span(bb, i) for i in range(3))
    check(near(spans[2], 22), f"pin length {spans[2]:.2f} != 22")
    check(spans[1] <= 8 + TOL, f"pin head wider than 8: {spans[1]:.2f}")

# Holes line up at every height
for h in range(150, 201, 10):
    bb, n, label, err = render("assembled", height=h, check_align=True)
    check(bb is not None and n > 0, f"pin holes do not line up at height {h}")
    if bb is not None:
        check(near(bb[0][2] + bb[1][2], 2 * 85), f"aligned hole not centred at z=85 for height {h}")
    bb, n, label, err = render("assembled", height=h)
    check(bb is not None and near(bb[1][2], h + STUD_LEN), f"assembled top != height+stud at {h}")

# A height between the holes must not line up
bb, n, label, err = render("assembled", height=155, check_align=True)
check(bb is None or n == 0, "holes line up at 155, which is between settings")

# Reprint plate: two inner posts upright
bb, n, label, err = render("inner_print")
if bb is None:
    failures.append(f"inner_print did not render: {err}")
else:
    check(near(bb[0][2], 0) and near(bb[1][2], INNER_LEN + STUD_LEN), f"inner_print z {bb[0][2]:.2f}..{bb[1][2]:.2f}")
    # two identical posts 20 apart: each one gives the other's stud time to cool
    check(near(span(bb, 0), 20 + 11.6) and near(span(bb, 1), 11.6), f"inner_print is not two posts side by side ({span(bb,0):.2f} x {span(bb,1):.2f})")
    check(span(bb, 0) < 60 and span(bb, 1) < 60, "inner_print plate too spread out")

if failures:
    print("FAIL")
    print("\n".join(failures))
    sys.exit(1)
print("PASS")
