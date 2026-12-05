// 5.25" bay filler: perforated grille, top/bottom lips, side walls and wings
// (wings: two arms with a slot, hole D, screw seat M, catch tabs T)
// All dimensions in mm. Coordinates as seen from the front:
// X = width, Y = height, Z = depth backwards. Origin = bottom-left corner
// of the front face, Z = 0 is the front face.

/* [Panel] */
panel_w = 148;      // overall width
panel_h = 42;       // overall height
panel_t = 1.2;      // grille thickness (keep a multiple of your layer height)

/* [Holes] */
hole_d          = 3;   // hole diameter
cols            = 36;  // holes per row
rows            = 11;  // number of rows
edge_long       = 1;   // hole edge -> top/bottom edge
edge_short_near = 1;   // hole edge -> side edge, near side
edge_short_far  = 3;   // hole edge -> side edge, far side

/* [Lips] */
lip_t     = 1.0;    // flange thickness; <= edge_long keeps the top/bottom holes clear
lip_depth = 7;      // depth of the main flange, from the front face
end_len   = 2;      // length of the shallow section at each end
end_depth = 4;      // depth of the shallow end sections, from the front face
step_r    = 1;      // radius of both corners of the step (inner and outer)
front_r   = 0.5;    // radius of the edges where the front face meets a lip or side wall

/* [Side walls] */
side_t     = 1.0;   // side wall thickness; <= edge_short_near keeps the edge holes clear
side_depth = 4;     // E: front face -> step inward
inner_span = 144;   // between the wings' inner faces: the 143 mm caddy sits between them

/* [Wings] */
// Measured on the original: [depth back from the front face,
// distance down from the wing's top edge]
wing_t    = 1.2;        // thickness; inner faces are fixed by inner_span, so it grows outward
wing_h    = 41.5;       // H
top_len   = 20;         // A: straight top edge
top_drop  = 3;          // B: step down at its end
bot_len   = 20;         // K: straight bottom edge
bot_rise  = 2;          // L: step up at its end
tip_r     = 3;          // radius of both arm tips (C = G = 40)
d_pos     = [37, 19];   // D: centre of the hole in the upper arm
d_hole    = 3;          // D: hole diameter
upper_w   = 10;         // P: upper arm width, vertically through D
j_pos     = [37, 30.5]; // J: centre of the lower arm's rounded tip (the dome is left out)
lower_w   = 6;          // Q: lower arm width, vertically through J
slot_root = [23, 26];   // F: centre of the slot's rounded end
slot_w    = 1;          // F: slot width there
slot_gap  = 4;          // S: gap between the arms at the tips
t_x       = 13;         // T: centre of both tabs, back from the front face
t_y       = [12.8, 28.8]; // T: centres of the upper and lower tab, down from the top edge
t_len     = 7;          // T: length along the wing (the trapezoid's base)
t_ht      = 4;          // T: height
t_top     = 5;          // T: length of the trapezoid's top
t_h       = 2;          // T: how far it stands out of the inner face
m_pos     = [20, 20.5]; // M: centre of the screw seat
m_hole    = 3.5;        // M: through hole (#6-32 UNC clearance; takes M3 too)
m_head_d  = 7;          // M: 90-degree countersink diameter on the outer face
m_boss_d  = 8.5;        // M: boss diameter where it leaves the inner face
m_boss_top_d = 5.5;     // M: boss diameter at its tip
m_boss_h  = 2.0;        // M: boss height above the inner face (2.5 measured incl. 0.5 mm steel)
wing_r    = 1;          // corner radius of the outline

/* [Print tuning] */
hole_comp = 0;      // add e.g. 0.1-0.2 if printed holes come out undersized
$fn = 48;

// ---- Derived values (centre-to-centre pitch) ----
pitch_x = (panel_w - edge_short_near - edge_short_far - hole_d) / (cols - 1); // 4.0286
pitch_y = (panel_h - 2 * edge_long - hole_d) / (rows - 1);                    // 3.7

echo(str("Horizontal pitch: ", pitch_x, " mm, web: ", pitch_x - hole_d, " mm"));
echo(str("Vertical pitch:   ", pitch_y, " mm"));
echo(str("Diagonal web:     ", sqrt(pow(pitch_x / 2, 2) + pow(pitch_y, 2)) - hole_d, " mm"));

// ---------------- Grille ----------------

// Rows 1, 3, 5 ... (index 0, 2, 4 ...) start 1 mm from the left edge,
// rows 2, 4 ... start 3 mm from the left edge (mirror image).
function row_x0(r) = (r % 2 == 0 ? edge_short_near : edge_short_far) + hole_d / 2;
function row_y(r)  = edge_long + hole_d / 2 + r * pitch_y;

module hole_pattern() {
    for (r = [0 : rows - 1], c = [0 : cols - 1])
        translate([row_x0(r) + c * pitch_x, row_y(r), -0.01])
            cylinder(d = hole_d + hole_comp, h = panel_t + 0.02);
}

module grille() {
    difference() {
        cube([panel_w, panel_h, panel_t]);
        hole_pattern();
    }
}

// ---------------- Lips ----------------

// Children plus a mirror copy at the right-hand end of the panel
module at_both_ends() {
    children();
    translate([panel_w, 0]) mirror([1, 0]) children();
}

// Outline of one lip seen from above: x along the width, y = depth backwards.
// 7 mm deep along the middle, 4 mm deep for the last 2 mm at each end,
// with a single step rounded by an inner and an outer radius.
module lip_outline() {
    difference() {
        union() {
            square([panel_w, end_depth]);
            translate([end_len, 0]) square([panel_w - 2 * end_len, lip_depth]);
            // inner (concave) fillet at the foot of the step
            at_both_ends() difference() {
                translate([end_len - step_r, end_depth]) square(step_r);
                translate([end_len - step_r, end_depth + step_r]) circle(r = step_r);
            }
        }
        // outer (convex) rounding at the top of the step
        at_both_ends() difference() {
            translate([end_len, lip_depth - step_r]) square(step_r);
            translate([end_len + step_r, lip_depth - step_r]) circle(r = step_r);
        }
    }
}

// Both lips, flush with the top and bottom edges, material going inward
module lips() {
    for (y = [lip_t, panel_h])
        translate([0, y, 0]) rotate([90, 0, 0])
            linear_extrude(lip_t) lip_outline();
}

// ---------------- Side walls and wings ----------------

wing_top = (panel_h + wing_h) / 2;      // the wing is centred on the panel height
jog      = (panel_w - inner_span) / 2 - wing_t;  // wing's outer face, in from the side edge
assert(jog >= 0, "wings too thick for inner_span");
low_top  = j_pos[1] - lower_w / 2;      // lower arm, top edge at the tip
low_bot  = j_pos[1] + lower_w / 2;      // lower arm, bottom edge at the tip
up_bot   = low_top - slot_gap;          // upper arm, bottom edge at the tip
up_top   = up_bot - upper_w;            // upper arm, top edge at the tip
wing_z0  = side_depth - wing_t;         // the wing starts inside the step plate

function wp(p)   = [p[0], wing_top - p[1]];   // measured -> 2D [depth, height]
function wpts(l) = [for (p = l) wp(p)];
function line_at(a, b, x) = a[1] + (b[1] - a[1]) * (x - a[0]) / (b[0] - a[0]);

module round_convex(r)  offset(r = r)  offset(delta = -r) children();
module round_concave(r) offset(r = -r) offset(delta = r)  children();

module wing_body() {
    polygon(wpts([
        [wing_z0, 0], [top_len, 0], [top_len, top_drop],
        [d_pos[0], up_top], [d_pos[0], up_bot],
        [j_pos[0], low_top], [j_pos[0], low_bot],
        [bot_len, wing_h - bot_rise], [bot_len, wing_h], [wing_z0, wing_h]
    ]));
    // rounded arm tips around D and J
    hull() {
        translate(wp(d_pos)) circle(r = tip_r);
        polygon(wpts([[d_pos[0] - 1, up_top], [d_pos[0], up_top],
                      [d_pos[0], up_bot], [d_pos[0] - 1, up_bot]]));
    }
    hull() {
        translate(wp(j_pos)) circle(r = tip_r);
        polygon(wpts([[j_pos[0] - 1, low_top], [j_pos[0], low_top],
                      [j_pos[0], low_bot], [j_pos[0] - 1, low_bot]]));
    }
}

// V-shaped slot between the arms: slot_w wide at F, slot_gap wide at the tips
module wing_slot() {
    a1 = [slot_root[0], slot_root[1] - slot_w / 2];
    a2 = [slot_root[0], slot_root[1] + slot_w / 2];
    b1 = [d_pos[0], up_bot];
    b2 = [j_pos[0], low_top];
    far = d_pos[0] + 10;
    translate(wp(slot_root)) circle(d = slot_w);
    polygon(wpts([a1, [far, line_at(a1, b1, far)], [far, line_at(a2, b2, far)], a2]));
}

// The wing seen from the side: 2D x = depth, 2D y = height
module wing_outline() {
    difference() {
        round_convex(wing_r) difference() {
            round_concave(wing_r) wing_body();
            wing_slot();
        }
        translate(wp(d_pos)) circle(d = d_hole);
    }
}

// T: tabs on the inner face, printed solid (the outer face stays flush).
// Seen from above, each is an isosceles trapezoid: t_len long on the wing,
// t_top long on top, standing t_h out of the inner face.
module t_tabs() {
    xi = jog + wing_t;                   // inner face
    for (v = t_y)
        translate([0, wing_top - v + t_ht / 2, 0]) rotate([90, 0, 0])
            linear_extrude(t_ht)
                polygon([[xi - 0.01, t_x - t_len / 2], [xi - 0.01, t_x + t_len / 2],
                         [xi + t_h, t_x + t_top / 2], [xi + t_h, t_x - t_top / 2]]);
}

// M: countersunk screw seat. The boss stands out of the inner face so the
// screw head can sit flush with the outer face.
module m_boss() {
    c = wp(m_pos);
    translate([jog + wing_t - 0.01, c[1], c[0]]) rotate([0, 90, 0])
        cylinder(d1 = m_boss_d, d2 = m_boss_top_d, h = m_boss_h + 0.01);
}

module m_cut() {
    c = wp(m_pos);
    translate([jog, c[1], c[0]]) rotate([0, 90, 0]) {
        translate([0, 0, -1]) cylinder(d = m_hole, h = wing_t + m_boss_h + 2);
        translate([0, 0, -0.01]) cylinder(d1 = m_head_d, d2 = 0, h = m_head_d / 2);
    }
}

// Left-hand end: side wall -> step inward -> wing (mirrored for the right)
module side_and_wing() {
    // side wall along the short edge, from the front face to the step
    cube([side_t, panel_h, side_depth]);
    // the step inward, at the back of the side wall
    translate([0, 0, side_depth - wing_t]) cube([jog + wing_t, panel_h, wing_t]);
    // 45-degree support under the part of the step that overhangs the side
    // wall, so the root of the wing doesn't print in mid-air (hidden inside)
    let (w = jog + wing_t - side_t, zt = side_depth - wing_t) if (w > 0)
        translate([0, panel_h, 0]) rotate([90, 0, 0]) linear_extrude(panel_h)
            polygon([[side_t - 0.01, zt - w - 0.01], [side_t - 0.01, side_depth - 0.01],
                     [side_t + w, side_depth - 0.01], [side_t + w, zt]]);
    // fillet between the step and the wing's outer face
    // (only as tall as the wing, overlapping a hair, so no paper-thin edges)
    let (fr = min(step_r, jog)) if (fr > 0)
        translate([0, wing_top, 0]) rotate([90, 0, 0]) linear_extrude(wing_h)
            difference() {
                translate([jog - fr, side_depth - 0.01]) square(fr + 0.02);
                translate([jog - fr, side_depth + fr]) circle(r = fr);
            }
    // the wing: outer face at x = jog, inner face at x = jog + wing_t
    difference() {
        union() {
            multmatrix([[0, 0, 1, jog], [0, 1, 0, 0], [1, 0, 0, 0], [0, 0, 0, 1]])
                linear_extrude(wing_t) wing_outline();
            m_boss();
        }
        m_cut();
    }
    t_tabs();
}

// ---------------- Front edges ----------------

// Rounds the long front edges (front face -> lip) with front_r
module front_edge_round() {
    difference() {
        translate([-1, -0.01, -0.01]) cube([panel_w + 2, front_r + 0.01, front_r + 0.01]);
        translate([-1.5, front_r, front_r]) rotate([0, 90, 0])
            cylinder(r = front_r, h = panel_w + 3);
    }
}

// ... and the short ones (front face -> side wall)
module front_edge_round_short() {
    difference() {
        translate([-0.01, -1, -0.01]) cube([front_r + 0.01, panel_h + 2, front_r + 0.01]);
        translate([front_r, -1.5, front_r]) rotate([-90, 0, 0])
            cylinder(r = front_r, h = panel_h + 3);
    }
}

module front_edge_cuts() {
    front_edge_round();
    translate([0, panel_h, 0]) mirror([0, 1, 0]) front_edge_round();
    front_edge_round_short();
    translate([panel_w, 0, 0]) mirror([1, 0, 0]) front_edge_round_short();
}

// ---------------- Assembly ----------------

module bay_filler() {
    difference() {
        union() {
            grille();
            lips();
            side_and_wing();
            translate([panel_w, 0, 0]) mirror([1, 0, 0]) side_and_wing();
        }
        front_edge_cuts();
    }
}

bay_filler();
