# Webcam stand — design

## Intent
A desk stand that holds a webcam 10–15 cm above the desk, as slim as possible
while staying stable. The webcam has a 1/4"-20 tripod hole underneath.

## Goals / non-goals
- Goal: height adjustable from 100 to 150 mm in 10 mm steps, locked by a pin.
- Goal: thin post, low flat base; doesn't tip with the camera on top.
- Non-goal: stepless adjustment, tilt/pan joint (the webcam's own hinge does that).
- Anti-goal: camera wobbling or spinning on the post.

## Approaches considered
1. **Telescoping square post + pin** — chosen. Thinnest, can't rotate, repeatable heights.
2. Telescoping post + thumbscrew clamp — any height, but can slip and adds a side bump.
3. Threaded post — stepless, but rotates the camera and needs a ~20 mm post.

## Design (proposed dimensions, all mm)
- **Height** is measured desk → top of the inner post (the camera's underside).
- **Base**: round plate Ø90, 4 thick, chamfered top edge. Shallow recess under it
  (Ø60 × 2) for optional coins/washers as ballast. *Dropped in build: its 60 mm
  ceiling bridge would sag; the cable clip handles tipping.*
- **Outer post**: 16 × 16 square tube, 2 walls, fused to the base centre,
  top at z = 90. One Ø4.4 cross hole at z = 85.
- **Inner post**: 11.6 × 11.6 solid square (0.2 clearance per side in a 12 bore),
  95 long. Ø4.4 cross holes at 15, 25, 35, 45, 55, 65 below its top → heights
  100, 110, 120, 130, 140, 150. At 150 it still overlaps the tube by 35.
- **Camera mount**: 1/4"-20 male thread stud, 4.5 long (shortened for shallow Logitech sockets), major Ø6.0, on top of the inner post,
  modelled in the .scad with a simple thread module (no external library).
- **Cable clip**: open hook on the back of the outer post, from the base top (z 4) to z 28,
  sized for a ~4–5 USB cable, so cable tugs act low (base stays Ø90; at 150 the
  stand tips at ~40 g sideways at the camera without it).
- **Pin**: Ø4 × 22 with a Ø8 head, so it fits through the 16 mm post with a little left over to grip.
- Print: three parts (base+outer post upright, inner post upright, pin lying flat).

## Files
`webcam_stand.scad` and `webcam_stand.stl` in the repo root, like the other designs.

## Left to the builder
Exact chamfers/fillets, thread tolerance tuning, and part layout on the plate.

## Revision 2026-12-21: taller inner post
The first print's stud failed (tiny layers on a tall thin post overheated).
- Height range is now 150–200 (existing base reused; the 90 tube allows ~50 travel).
- Inner post 145 long, holes 65–115 below its top; 35 still in the tube at 200.
- Reprint plate `webcam_stand_inner.stl`: two posts side by side (each cools the
  other's stud; Bambu Studio can't park the nozzle for min layer time).
  Slice with fan 100%, min layer time 10 s, 0.12 layers near the top, 5 mm brim.
