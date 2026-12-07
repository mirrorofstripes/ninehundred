// 120 mm fan frame
// Print orientation: front face on the bed, Z = depth toward the back.
// X = 126 mm side, Y = 142 mm side.

face_w    = 126;    // front face, short dimension (X)
face_h    = 142;    // front face, long dimension (Y)
depth     = 29.35;   // overall depth of the side walls, front face included
face_t    = 2.5;    // front face thickness
long_t    = 2.55;      // the two 142 mm sides
short_t   = 1.6;   // the two 126 mm sides, upper (un-reinforced) part
fan_d     = 119;    // circular cutout, centred

slope_len  = 3;     // long sides: length of the downslope, back from the front face
slope_drop = 1;     // long sides: how far it steps in at the front edge

// U notch in the back edge of one long side (the x = 0 side)
notch_w    = 8;     // width; the round end is a full semicircle across it
notch_d    = 7;     // depth from the back edge to the bottom of the round end
notch_off  = 24;    // from the nearer end of the frame to the notch's near edge

// Back edge of the short side at y = 0, measured along X from the x = 0 end.
// Each step: [start, width, how far it drops below the back edge]
sw_steps   = [[9.5, 3, 2.5],    // B, b: small step before the hook
              [22.5, 5, 8.5]];  // E, e: recess after the hook
hook_x     = 12.5;  // hook starts here (A + B)
hook_w     = 10;    // C
hook_h     = 7;     // c: above the back edge
bite_r     = 2;     // R: radius of the bite's round end (slot is 2 x bite_r tall)
bite_top   = 8;     // from the top of the hook down to the top of the slot
bite_d     = 5;     // how far the bite reaches into the hook from its right side
barb_t     = 3;     // hook thickness at the barb's peak (barb sticks out to the outside)
barb_len   = 2.8;   // ramp from the hook's tip (wall thickness) down to the peak, measured along the hook

// Reinforcement: lower part of the short wall is 2.5 thick in total
pad_full   = 2.5;   // total wall thickness in the reinforced part
pad_t      = 0.5;   // how much of it sits outside (142 + 2 x 0.5 = 143 overall); the rest goes inside
pad_top    = 8.5;   // from the back edge down to where the reinforcement starts
pad_len    = face_w / 2 + 0.01;  // along X from each end: half from each side = the whole wall

// Pocket: the short wall jogs inward into a U, open to the outside and the back
corner_len = 38;    // corner section, outer length from the x = 0 end to the pocket's first wall
pocket_len = 7.5;   // pocket's inside length, wall to wall
pocket_d   = 4.5;   // from the outer face of the un-reinforced wall (y = 0) to the pocket's bottom
pocket_bot = 2;     // thickness of the pocket's bottom; its side walls are short_t

// U notches in the back edge of both short sides (same X on both, not mirrored end to end)
// Each: [near edge along X from the x = 0 end, width, depth]; round end is a full semicircle
sw_notches = [[62, 4, 5]];

// Raised back edge on both short sides, only at the x = 0 end (the end with the long-side notch)
rise_x     = 35;    // where the back edge steps up
rise_h     = 3;     // how far above the back edge
rise_taper = 3;     // taper back down along the pocket's near side wall, ending at the pocket's back face

// Fan mounting bosses on the inside of the face, in two diagonal corners
boss_r     = 1.9;   // radius
boss_h     = 10;    // height above the inner side of the face
boss_pitch = 105;   // standard 120 mm fan hole spacing, square, centred on the fan cutout
                    // (measured: 144.5 inner-to-inner diagonal + 4.2 hole = 148.7 ≈ 105 x √2 = 148.5)

// Screw bosses on the outside of both short walls (same X on both)
sb_x       = [16, 59, 102];  // near edge of each boss, along X from the x = 0 end (the notched long side)
sb_w       = 8;     // width; the round end is a full semicircle across it
sb_len     = 14;    // from the front face up to the top of the round end
sb_out     = 2;     // how far it stands into the frame from the reinforced inner face
sb_rec     = 2;     // matching recess on the outside, same shape: how deep into the wall
sb_hole_d  = 2.5;   // M3 pilot: tap it, or let the M3 screw cut its own thread
sb_hole_e  = 8;     // from the front face to the hole's near edge
sb_tube_l  = 2;     // tube around the hole, standing out of each boss into the frame
sb_tube_w  = 1;     // its wall thickness

// Triangular supports on the inner side (towards the middle) of the outer two screw bosses
gus_t      = 2;     // thickness along X: fills the gap between the boss and the T-tab slot
gus_base   = 4;     // along the face, out from the wall's inner face
                    // height: up the wall to the top of the boss (sb_len from the front face)

// Slots for the bay brackets' T tabs: one on each side of every screw boss
ts_gap     = 2;     // from the recess's edge to the slot
ts_w       = 4.3;   // along X
ts_len     = 5;     // along the depth, starting at the front edge of the frame

$fn = 180;

module outer() {
    hull() {
        // front edge, stepped in on the long sides
        translate([slope_drop, 0, 0])
            cube([face_w - 2 * slope_drop, face_h, 0.01]);
        // full width from the end of the slope to the back
        translate([0, 0, slope_len])
            cube([face_w, face_h, depth - slope_len]);
    }
}

module fan_frame() {
    difference() {
        union() {
            difference() {
                union() {
                    outer();
                    at_corners() { short_wall_hook(); short_wall_pad(); }
                }
                // open box behind the front face
                translate([long_t, short_t, face_t])
                    cube([face_w - 2 * long_t, face_h - 2 * short_t, depth]);
            }
            at_corners() { pocket_body(); short_wall_pad_inner(); }   // added after the box is hollowed out
            for (my = [0, 1])
                translate([0, my * face_h, 0]) mirror([0, my, 0])
                    raised_edge();
            fan_bosses();
            for (my = [0, 1])
                translate([0, my * face_h, 0]) mirror([0, my, 0])
                    { screw_bosses(); gussets(); }
        }
        at_corners() { short_wall_cuts(); pocket_cut(); }
        // U notch in one long side
        u_notch();
        // U notches in both short sides, at the same X
        for (my = [0, 1])
            translate([0, my * face_h, 0]) mirror([0, my, 0])
                short_wall_notches();
        // M3 holes through the screw bosses and the wall
        for (my = [0, 1])
            translate([0, my * face_h, 0]) mirror([0, my, 0])
                { screw_holes(); screw_recesses(); t_slots(); }
        // fan cutout
        translate([face_w / 2, face_h / 2, -1])
            cylinder(d = fan_d, h = face_t + 2);
    }
}

module u_notch() {
    r = notch_w / 2;
    translate([-1, notch_off + r, depth - notch_d + r])
        rotate([0, 90, 0]) {
            cylinder(r = r, h = long_t + 2);
            translate([-(notch_d - r) - 1, -r, 0])
                cube([notch_d - r + 1, notch_w, long_t + 2]);
        }
}

// the corner section is modelled at x = 0, y = 0 and mirrored into all four corners
module at_corners() {
    for (mx = [0, 1], my = [0, 1])
        translate([mx * face_w, my * face_h, 0])
            mirror([mx, 0, 0]) mirror([0, my, 0])
                children();
}

// thicker lower part of the short wall, following the long side's downslope at the corner
module short_wall_pad() {
    zt = depth - pad_top;
    hull() {
        translate([slope_drop, -pad_t, 0])
            cube([pad_len - slope_drop, pad_t + 0.01, 0.01]);
        translate([0, -pad_t, slope_len])
            cube([pad_len, pad_t + 0.01, zt - slope_len]);
    }
}

// inner part of the reinforcement: brings the lower wall to pad_full
module short_wall_pad_inner() {
    t = pad_full - pad_t - short_t;
    if (t > 0)
        translate([long_t - 0.01, short_t - 0.01, face_t - 0.01])
            cube([pad_len - long_t + 0.01, t + 0.01, depth - pad_top - face_t + 0.01]);
}

// pocket: outer block of the U jog, standing on the front face
module pocket_body() {
    translate([corner_len, short_t - 0.01, face_t - 0.01])
        cube([pocket_len + 2 * short_t, pocket_d + pocket_bot - short_t + 0.01, depth - face_t + 0.01]);   // inner face at y = pocket_d + pocket_bot
}

// pocket: the hollow, open to the outside, the back and through the front face
module pocket_cut() {
    translate([corner_len + short_t, -1, -1])
        cube([pocket_len, pocket_d + 1, depth + rise_h + 2]);
}

// raised back edge: steps up at rise_x, turns the corner into the pocket's near side wall
// and tapers down along it, back to the back edge where it meets the pocket's bottom
module raised_edge() {
    // along the short wall, up to the pocket
    translate([rise_x, 0, depth - 0.01])
        cube([corner_len - rise_x + 0.01, short_t, rise_h + 0.01]);
    // along the pocket's near side wall (runs in Y), tapering off
    translate([corner_len, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(short_t)
                polygon([[0, depth - 0.01], [0, depth + rise_h],
                         [pocket_d + pocket_bot - rise_taper, depth + rise_h],
                         [pocket_d + pocket_bot, depth - 0.01]]);   // ends at the pocket's back (inner) face
}

module short_wall_hook() {
    translate([hook_x, 0, depth - 0.01])
        cube([hook_w, short_t, hook_h + 0.01]);
    // barb: ramp from the tip out to barb_t, then straight back to the wall (the catch)
    zt = depth + hook_h;
    translate([hook_x, 0, 0])
        rotate([90, 0, 90])
            linear_extrude(hook_w)
                polygon([[0.01, zt], [-(barb_t - short_t), zt - barb_len], [0.01, zt - barb_len]]);
}

module short_wall_cuts() {
    // 0.01 extra depth keeps the recess floor off the reinforcement's top (clean mesh)
    for (s = sw_steps)
        translate([s[0], -1, depth - s[2] - 0.01])
            cube([s[1], pad_full + 1, s[2] + 1.01]);
    // bite: a horizontal U slot into the hook's right side, opening into the recess
    cx = hook_x + hook_w - (bite_d - bite_r);   // centre of the round end
    cz = depth + hook_h - bite_top - bite_r;
    translate([cx, -1, cz])
        rotate([-90, 0, 0])
            cylinder(r = bite_r, h = short_t + 2);
    translate([cx, -1, cz - bite_r])
        cube([bite_d - bite_r + 0.01, short_t + 2, 2 * bite_r]);
}

module short_wall_notches() {
    for (n = sw_notches) {
        r = n[1] / 2;
        translate([n[0] + r, -1, depth - n[2] + r]) {
            rotate([-90, 0, 0])
                cylinder(r = r, h = pad_full + 2);
            translate([-r, 0, 0])
                cube([n[1], pad_full + 2, n[2] - r + 1]);
        }
    }
}

// first boss in the corner at x = 0, y = face_h (far end of the notched long side),
// second one point-mirrored through the centre of the frame
module fan_bosses() {
    p = [face_w / 2 - boss_pitch / 2, face_h / 2 + boss_pitch / 2];
    for (q = [p, [face_w - p[0], face_h - p[1]]])
        translate([q[0], q[1], face_t - 0.01])
            cylinder(r = boss_r, h = boss_h + 0.01);
}

// tombstone-shaped pads on the inside of the short wall at y = 0, standing on the front face
module screw_bosses() {
    r = sb_w / 2;
    inner = pad_full - pad_t;   // inner face of the reinforced wall
    for (x = sb_x)
        translate([x + r, inner + sb_out, 0])
            rotate([90, 0, 0])
                linear_extrude(sb_out + 0.01)
                    hull() {
                        translate([-r, 0]) square([sb_w, 0.01]);
                        translate([0, sb_len - r]) circle(r = r);
                    }
    // tubes extending the screw holes further into the frame
    for (x = sb_x)
        translate([x + r, inner + sb_out - 0.01, sb_hole_e + sb_hole_d / 2])
            rotate([-90, 0, 0])
                cylinder(d = sb_hole_d + 2 * sb_tube_w, h = sb_tube_l + 0.01);
}

// same tombstone shape recessed into the outside of the wall, open at the front face
module screw_recesses() {
    r = sb_w / 2;
    for (x = sb_x)
        translate([x + r, -pad_t + sb_rec, 0])
            rotate([90, 0, 0])
                linear_extrude(sb_rec + 1)
                    hull() {
                        translate([-r, -1]) square([sb_w, 0.01]);
                        translate([0, sb_len - r]) circle(r = r);
                    }
}

// right-triangle gussets standing on the face against the wall, next to the first and last boss
module gussets() {
    inner = pad_full - pad_t;
    for (x = [sb_x[0] + sb_w - 0.01, sb_x[len(sb_x) - 1] - gus_t + 0.01])
        translate([x, 0, 0])
            rotate([90, 0, 90])
                linear_extrude(gus_t)
                    polygon([[inner - 0.01, face_t - 0.01], [inner + gus_base, face_t - 0.01],
                             [inner - 0.01, sb_len]]);
}

// rectangular slots through the wall, open at the front edge, either side of each boss
module t_slots() {
    for (x = sb_x, sx = [x - ts_gap - ts_w, x + sb_w + ts_gap])
        translate([sx, -pad_t - 1, -1])
            cube([ts_w, pad_full + 1, ts_len + 1]);   // through to the reinforced inner face
}

module screw_holes() {
    for (x = sb_x)
        translate([x + sb_w / 2, -pad_t - 1, sb_hole_e + sb_hole_d / 2])
            rotate([-90, 0, 0])
                cylinder(d = sb_hole_d, h = pad_full + sb_out + sb_tube_l + 2);
}

fan_frame();
