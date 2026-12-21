# Webcam Stand Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A printable desk stand that holds a webcam at 100–150 mm in 10 mm steps.

**Architecture:** One parametric `webcam_stand.scad` with a `part` selector
("all", "base", "inner", "pin", "assembled"), matching the repo's style (header
comment explaining how to print, top-level parameters, modules). A small Python
check script renders parts with the OpenSCAD CLI and asserts bounding boxes.

**Tech Stack:** OpenSCAD 2021.01 (`/usr/bin/openscad`), Python 3 stdlib for checks.

**Spec:** `docs/superpowers/specs/2026-12-21-webcam-stand-design.md`

## Global Constraints

- Base Ø90 × 4, chamfered top edge, ballast recess Ø60 × 2 underneath.
- Outer post 16 × 16 square tube, 2 walls (12 × 12 bore), top at z = 90, Ø4.4 cross hole at z = 85.
- Inner post 11.6 × 11.6 × 95 solid; Ø4.4 cross holes at 15, 25, 35, 45, 55, 65 below its top.
- 1/4"-20 male stud (Ø6.35 major, 1.27 pitch) ~6 long on the inner post top; own thread module, no libraries.
- Pin Ø4 × 22 with Ø8 head.
- Cable clip: open hook on the back of the outer post, ~20 above the desk, for a 4–5 mm cable.
- Height = desk → top of inner post (stud excluded).
- No external libraries. No supports needed for any part.

## Review Focus

1. Inner post binds in the tube (elephant's foot / tight tolerance) → it should slide by hand; check clearance is 0.2/side and add a 0.4 chamfer on the inner post's bottom edges.
2. Pin holes on inner and outer misaligned at a height setting → every listed height must line hole centres up exactly (test in Task 1, "assembled" at each height).
3. Printed thread too tight for the camera → major diameter slightly under 6.35 (use 6.2) and a lead-in chamfer.
4. Cable clip prints with an overhang that fails → hook must be printable upright (45° or less overhangs).
5. Pin hole overhang inside the 16 mm post sags → use a teardrop/diamond-topped hole profile for horizontal holes.

---

### Task 1: Stand geometry (base, outer post, clip, inner post, pin)

**Files:**
- Create: `webcam_stand.scad`
- Create: `tools/check_webcam_stand.py`

**Interfaces:**
- Produces: `part` = "base" | "inner" | "pin" | "assembled" | "all"; parameter `height` (100–150, used by "assembled"); modules `base_part()`, `inner_part()`, `pin_part()`, `hole_profile(d, len)` (teardrop horizontal hole).
- Check script: `bbox(part, **defs) -> ((xmin,ymin,zmin),(xmax,ymax,zmax))` renders via `openscad -o tmp.stl -D part="..."` and parses ASCII STL.

- [ ] **Step 1: Write checks** in `tools/check_webcam_stand.py`, run with `python3 tools/check_webcam_stand.py`, asserting (±0.3):
  - base: x/y span 90, z 0..90; clip protrudes at the back only (y min < −8) between z 10..30.
  - inner: x/y span 11.6, z span 95 (stud added in Task 2 will extend this — assert ≥95 then).
  - pin: max dimension 8 (head) and length 22.
  - For each `height` in 100..150 step 10: rendering `assembled` with an extra `-D check_align=true` (which unions only the overlap of the outer hole and the inner hole at that height) is non-empty — i.e. holes line up.
  - Every render exits 0 and prints no "WARNING: Object may not be a valid 2-manifold".
- [ ] **Step 2: Run, expect FAIL** (file missing).
- [ ] **Step 3: Implement** the modules with the Global Constraints values; inner post bottom placed so its top is at `height` in "assembled"; "all" places base (upright), inner post (upright) and pin (lying flat) side by side on the plate.
- [ ] **Step 4: Run checks, expect PASS.**
- [ ] **Step 5: Commit** `webcam_stand.scad tools/check_webcam_stand.py` — "Webcam stand: base, telescoping post, pin and cable clip".

### Task 2: 1/4"-20 thread stud

**Files:**
- Modify: `webcam_stand.scad` (add `module quarter20_stud(len=6)`; call it on top of `inner_part()`)
- Modify: `tools/check_webcam_stand.py`

**Interfaces:**
- Consumes: `inner_part()` from Task 1.
- Produces: `quarter20_stud(len)` — thread built with `linear_extrude(twist=-360*len/1.27)` of an offset circle profile, major Ø6.2, minor ≈Ø5.1, 0.5 top chamfer.

- [ ] **Step 1: Add checks:** inner z span = 95 + 6 (±0.3); stud x/y span ≤ 6.3; still manifold.
- [ ] **Step 2: Run, expect FAIL** (z span 95).
- [ ] **Step 3: Implement** `quarter20_stud`.
- [ ] **Step 4: Run, expect PASS.**
- [ ] **Step 5: Commit** — "Webcam stand: printed 1/4-20 camera stud".

### Task 3: Export STL

**Files:**
- Create: `webcam_stand.stl`

- [ ] **Step 1:** `openscad -o webcam_stand.stl -D 'part="all"' webcam_stand.scad` — exits 0, no manifold warning.
- [ ] **Step 2:** Run the check script once more — PASS.
- [ ] **Step 3: Commit** `webcam_stand.stl` — "Webcam stand: export STL".
