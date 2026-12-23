// Slide-on spine for US letter pages stapled along the left edge.
//
// A U-shaped channel that slides on from the top or bottom of the packet until
// the closed end stops it. The inside is roomy where the staples are, and the
// two lips grip the paper just past them.
//
// Print standing on its back (opening up), no supports, 5 mm brim. It is laid
// diagonally because 280 mm is longer than the Bambu A1's 256 mm bed.
// PETG keeps its grip better than PLA, which slowly relaxes when kept flexed.
//
// Print part = "fit" first: three short pieces marked with their lip gap.
// Slide each one on past a staple, then set lip_gap to the one that fits best.

part = "spine";        // "spine" or "fit"

// Pages
sheets = 23;
sheet_t = 0.1;         // ordinary 20 lb copy paper
page_h = 279.4;        // 11 in
staple_reach = 8.5;    // paper edge to the far side of the staples
staple_extra = 1.5;    // room for staple crown + folded legs, both sides together

// Spine
stack = sheets * sheet_t;          // 2.3
lip_gap = 2.1;                     // from the fit tests: 1.9 was slightly too tight
wall = 1.2;                        // sides; thin so they flex
back = 1.6;
grip = 1.5;                        // height of the gripping part of the lips
end_play = 0.6;
end_stop = 1.6;                    // thickness of the closed end
lead = 8;                          // tapered entry at the open end
chamfer = 0.6;

fit_gaps = [lip_gap - 0.3, lip_gap, lip_gap + 0.3];
fit_len = 30;

bed = 256;
brim = 5;

inner_w = stack + staple_extra;    // 3.8
outer_w = inner_w + 2 * wall;

function step(gap) = (inner_w - gap) / 2;   // how far each lip sticks in
function total_h(gap) = back + staple_reach + 2 * step(gap) + grip;

echo(stack = stack, inner_w = inner_w, outer_w = outer_w,
     height = total_h(lip_gap), covers = total_h(lip_gap) - back);
assert(lip_gap < inner_w, "Lips must be narrower than the staple space");
assert((page_h + end_play + end_stop + outer_w + 4 * brim) / sqrt(2) < bed,
       "Too long for the bed, even diagonally");

// Cross-section: x across the spine, y up from the bed.
module outline(gap) {
    w = outer_w / 2;
    h = total_h(gap);
    polygon([[-w + chamfer, 0], [w - chamfer, 0], [w, chamfer],
             [w, h - chamfer], [w - chamfer, h],
             [-w + chamfer, h], [-w, h - chamfer], [-w, chamfer]]);
}

module slot(gap) {
    s = step(gap);
    z1 = back + staple_reach;      // lips start, 45 degrees
    z2 = z1 + s;
    z3 = z2 + grip;                // flare, so pages bend over a slope
    z4 = z3 + s;
    i = inner_w / 2;
    g = gap / 2;
    polygon([[-i, back], [i, back], [i, z1], [g, z2], [g, z3], [i, z4],
             [i, z4 + 1], [-i, z4 + 1], [-i, z4], [-g, z3], [-g, z2], [-i, z1]]);
}

module along(len) {                // extrude along +y, cross-section upright
    translate([0, len, 0]) rotate([90, 0, 0]) linear_extrude(len) children();
}

module entry(gap) {                // widens the lips toward y = 0
    translate([0, 0, back]) linear_extrude(100)
        polygon([[-inner_w / 2, -1], [inner_w / 2, -1], [inner_w / 2, 0],
                 [gap / 2, lead], [-gap / 2, lead], [-inner_w / 2, 0]]);
}

module spine(gap, len, stop) {
    difference() {
        along(len + stop) outline(gap);
        translate([0, -1, 0]) along(len + 1 + (stop > 0 ? 0 : 1)) slot(gap);
        entry(gap);
    }
}

if (part == "spine") {
    len = page_h + end_play;
    rotate(45) translate([0, -(len + end_stop) / 2, 0]) spine(lip_gap, len, end_stop);
} else {
    for (k = [0 : len(fit_gaps) - 1])
        translate([(k - 1) * 20, -fit_len / 2, 0]) difference() {
            spine(fit_gaps[k], fit_len, 0);
            translate([outer_w / 2 - 0.4, fit_len / 2, back + staple_reach / 2])
                rotate([90, 0, 90]) linear_extrude(1)
                    text(str(fit_gaps[k]), size = 6, halign = "center", valign = "center");
        }
}
