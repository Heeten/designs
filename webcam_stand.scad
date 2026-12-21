// Webcam stand: holds a webcam 100-150 mm above the desk in 10 mm steps.
//
// A square inner post slides in a square tube on a flat round base, and a pin
// through both locks the height. The camera screws onto the printed 1/4"-20
// stud on top of the inner post. Push the camera's USB cable into the clip on
// the back of the post: a tug on the cable then pulls low on the stand instead
// of at the camera, so it doesn't tip. Coins or washers glued into the recess
// under the base add weight if wanted.
//
// Height = desk to the underside of the camera (top of the inner post).
//
// Print with no supports: base + tube upright, inner post upright (stud up),
// pin lying flat (its sides are flattened for that).

part = "all";      // "all", "base", "inner", "pin", "assembled"; "clip", "stud" for checks
height = 150;      // camera height for "assembled": 100, 110, ... 150
check_align = false; // with "assembled": show only where the pin holes' axes meet

$fn = 64;

// Base
base_d = 90;
base_h = 4;
base_chamfer = 1.5;
ballast_d = 60;    // recess underneath for coins/washers
ballast_h = 2;

// Outer tube
post_w = 16;
wall = 2;
bore = post_w - 2 * wall;     // 12
post_top = 90;                // tube top, above the desk
pin_z = 85;                   // tube's pin hole, above the desk

// Inner post
clearance = 0.2;              // per side
inner_w = bore - 2 * clearance;   // 11.6
inner_len = 95;
inner_chamfer = 0.4;          // bottom edge, so it starts into the tube easily
hole_offsets = [15, 25, 35, 45, 55, 65];   // below the top -> heights 100..150

// Pin
pin_hole_d = 4.4;
pin_d = 4;
pin_len = 22;                 // overall, including the head
pin_head_d = 8;
pin_head_h = 2;
pin_flat = 0.4;               // taken off two sides so it prints lying flat

// 1/4"-20 camera stud
stud_len = 6;
stud_major = 6.2;             // a little under 6.35 so the camera threads on freely
stud_minor = 5.1;
stud_pitch = 25.4 / 20;
stud_chamfer = 0.5;

// Cable clip
cable_d = 5;                  // fits a 4-5 mm USB cable
clip_wall = 1.6;
clip_gap = 3.4;               // snap-in opening
clip_z = [12, 28];            // around 20 mm above the desk

// A horizontal hole along x, centred on the origin, with a pointed top so it
// prints without sagging.
module hole_profile(d, len) {
    rotate([90, 0, 90])
        linear_extrude(len, center = true)
            union() {
                circle(d = d);
                polygon([[-d / 2 * sqrt(0.5), d / 2 * sqrt(0.5)],
                         [0, d / 2 * sqrt(2)],
                         [d / 2 * sqrt(0.5), d / 2 * sqrt(0.5)]]);
            }
}

module cable_clip() {
    r_in = cable_d / 2;
    r_out = r_in + clip_wall;
    cy = -post_w / 2 - r_out - 0.4;
    translate([0, 0, clip_z[0]]) linear_extrude(clip_z[1] - clip_z[0]) {
        difference() {
            translate([0, cy]) circle(r_out);
            translate([0, cy]) circle(r_in);
            // opening on the +x side
            translate([0, cy - clip_gap / 2]) square([r_out + 1, clip_gap]);
        }
        // web joining the ring to the back of the tube
        translate([-3, -post_w / 2 - 1]) square([6, 1.2 - 0.0]);
    }
}

module base_part() {
    difference() {
        union() {
            // chamfered disc
            cylinder(d1 = base_d, d2 = base_d, h = base_h - base_chamfer);
            translate([0, 0, base_h - base_chamfer])
                cylinder(d1 = base_d, d2 = base_d - 2 * base_chamfer, h = base_chamfer);
            // tube
            translate([-post_w / 2, -post_w / 2, 0]) cube([post_w, post_w, post_top]);
            cable_clip();
        }
        translate([-bore / 2, -bore / 2, base_h]) cube([bore, bore, post_top]);
        translate([0, 0, -0.01]) cylinder(d = ballast_d, h = ballast_h + 0.01);
        translate([0, 0, pin_z]) hole_profile(pin_hole_d, post_w + 2);
    }
}

module quarter20_stud(len = stud_len) {
    e = (stud_major - stud_minor) / 4;
    r = (stud_major + stud_minor) / 4;
    intersection() {
        // negative twist: right-hand thread
        linear_extrude(len, twist = -360 * len / stud_pitch, slices = ceil(len / stud_pitch * 36))
            translate([e, 0]) circle(r);
        union() {
            cylinder(d = stud_major + 1, h = len - stud_chamfer);
            translate([0, 0, len - stud_chamfer])
                cylinder(d1 = stud_major + 1, d2 = stud_minor - 2 * stud_chamfer, h = stud_chamfer + 0.01);
        }
    }
}

// Built with its top at z = 0, hanging below, so heights are easy to place.
module inner_part() {
    difference() {
        hull() {
            translate([-inner_w / 2 + inner_chamfer, -inner_w / 2 + inner_chamfer, -inner_len])
                cube([inner_w - 2 * inner_chamfer, inner_w - 2 * inner_chamfer, 1]);
            translate([-inner_w / 2, -inner_w / 2, -inner_len + inner_chamfer])
                cube([inner_w, inner_w, inner_len - inner_chamfer]);
        }
        for (o = hole_offsets) translate([0, 0, -o]) hole_profile(pin_hole_d, inner_w + 2);
    }
    translate([0, 0, -0.01]) quarter20_stud();
}

// Lying along x, flat side down.
module pin_part() {
    h = pin_head_d - 2 * pin_flat;
    intersection() {
        rotate([0, 90, 0]) {
            cylinder(d = pin_head_d, h = pin_head_h);
            cylinder(d = pin_d, h = pin_len);
            // eased tip
        }
        translate([-1, -pin_head_d, -pin_d / 2 + pin_flat])
            cube([pin_len + 2, 2 * pin_head_d, pin_d - 2 * pin_flat]);
    }
    // head keeps its full width so it's easy to grip, but same thickness
}

module assembled() {
    base_part();
    color("orange") translate([0, 0, height]) inner_part();
    color("red") translate([-post_w / 2 - pin_head_h, 0, pin_z]) pin_part();
}

module alignment() {
    // thin rods on each hole's axis: they meet only when the holes line up
    intersection() {
        translate([0, 0, pin_z]) rotate([0, 90, 0]) cylinder(d = 0.5, h = post_w, center = true, $fn = 8);
        union() for (o = hole_offsets)
            translate([0, 0, height - o]) rotate([0, 90, 0]) cylinder(d = 0.5, h = post_w, center = true, $fn = 8);
    }
}

if (part == "base") base_part();
else if (part == "clip") cable_clip();
else if (part == "stud") quarter20_stud();
else if (part == "inner") translate([0, 0, inner_len]) inner_part();
else if (part == "pin") translate([0, 0, pin_d / 2 - pin_flat]) pin_part();
else if (part == "assembled") { if (check_align) alignment(); else assembled(); }
else if (part == "all") {
    base_part();
    translate([60, 0, inner_len]) inner_part();
    translate([-75, 30, pin_d / 2 - pin_flat]) pin_part();
}
