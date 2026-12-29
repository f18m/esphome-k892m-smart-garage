// Version: v9 (27/12/2026)
// 240 x 100 x 75 mm enclosure for 4 PCBs, lid with 4 screws
// Units: mm

/* [View] */
view = "print";   // ["print", "assembled", "base", "lid", "layout"]
show_pcb = true;  // component blocks in "assembled" view

/* [Box - OUTER dimensions] */
L = 240;            // length (X)
W = 100;            // width (Y)
H = 75;             // total height, lid included (Z)
wall = 2.5;
floor_th = 3;
lid_th = 3;
radius = 4;         // vertical edge radius

/* [M3 lid screws] */
d_boss = 9;
d_boss_hole = 2.6;  // hole in the boss (self-tapping screw)
boss_hole_depth = 15;
d_clearance = 3.4;
d_head = 6.4;      // countersink for flat-head screw

/* [PCB standoffs] */
h_standoff = 8;
h_esp32 = 35;       // ESP32: room for connectors under the board
d_standoff = 7;

// ESP32 standoffs. Right/left: seen with the MeanWell at the top
d_esp_left = 7;        // left standoffs
d_esp_tip = 4.2;   // tip of right standoffs (0.8 around the hole)
h_esp_tip = 20;    // length of the thin section, from the top
esp_thin_side = -1;     // side with thin tips: -1 = lower Y, 1 = higher Y
d_pcb_hole = 2.6;   // 2.6 for M3, 2.1 for M2.5
pcb_margin = 4;    // from hole center to PCB edge

/* [PCB] */
// [ surface, center_X, center_Y, spacing_X, spacing_Y, standoff_height ]
// surface: "floor" or "lid"
// center_X / center_Y: PCB center, measured from the outer corner of the box
// spacing_X / spacing_Y: distance between standoff CENTERS
pcb = [
    ["floor", 170, 50, 39, 67, h_standoff],  // PCB 1 "AC Detection", rotated 90°
    ["floor",  66, 67, 24, 34, h_standoff],  // PCB 2 "limit switch perfboard"
    ["floor",  47, 25, 66, 13, h_standoff],  // PCB 3 "motor control relay"
    ["floor",  32, 67, 23, 47, h_esp32]      // PCB 4 "ESP32"
];
// labels (one string per line), same order as the PCBs
names = [
    ["AC Detection", "Module"], 
    ["Limit switch", "perfboard"],
    ["motor control relay"], 
    ["ESP32", "DevKit"]
];

/* [15 x 15 terminal blocks, one central M3 screw] */
terminals = [[102, 70], [102, 30]];  // [X, Y] of the center
term_side = 15;
h_term = 15;           // estimated height
term_names = ["5V", "3.3V"];   // same order as the terminal blocks
x_term_label = 116;

/* [Floor guide labels] */
h_text = 0.6;       // emboss height
w_outline = 1.2;       // width of the outline under each PCB
h_outline = 0.6;       // outline emboss height

/* [230 V divider wall] */
div_x = 136;           // face toward the low-voltage side
div_th = 2.5;
d_passthrough = 8;       // hole for low-voltage wires
passthroughs = [[25, 25], [50, 25], [75, 25]];  // [Y, Z] of each hole

/* [Cable holes] */
d_cable_hole = 14;
// [X, Y] of the center of each floor hole
cable_holes = [[127, 80], [127, 20],   // low voltage, in front of the terminal blocks
             [202, 80], [202, 20]];  // 230 V, just below the MeanWell

/* [MeanWell power supply] */
psu = [28, 75, 45];   // [depth from wall (X), width (Y), height (Z)]
psu_side = "right";  // "left" (X = 0) or "right" (X = L)
psu_z = 18;           // height of its bottom face, from the outer bottom

/* [MeanWell mounting holes, on the short wall] */
mw_z = 35;             // height of hole centers, from the outer bottom
mw_spacing = 39;     // spacing along Y, centered on the power supply
mw_d = 3.4;            // M3 screw
mw_countersink = 6.4;    // outer countersink (set = mw_d to remove it)

/* [Layout] */
h_pcb = 20;            // estimated height of each PCB with components

/* [Hidden] */
$fn = 48;
e = 0.01;
H_base = H - lid_th;
off = wall + d_boss/2 - 0.5;   // screw boss position
bosses = [[off, off], [L-off, off], [off, W-off], [L-off, W-off]];

// ---------- Checks (messages appear in the console) ----------
function half_size(p) = [p[3]/2 + pcb_margin, p[4]/2 + pcb_margin];

psu_pos = [psu_side == "left" ? wall : L-wall-psu[0],
            (W-psu[1])/2, psu_z];

// [name, x, y, z, dx, dy, dz]
function pcb_box(i) = let(p = pcb[i], s = half_size(p),
    z = p[0] == "floor" ? floor_th + p[5] : H_base - p[5] - h_pcb)
    [str("PCB ", i+1), p[1]-s[0], p[2]-s[1], z, 2*s[0], 2*s[1], h_pcb];
boxes = concat(
    [for (i = [0:len(pcb)-1]) pcb_box(i)],
    [for (m = terminals) ["terminal block", m[0]-term_side/2, m[1]-term_side/2,
        floor_th+h_standoff, term_side, term_side, h_term]],
    [["power supply", psu_pos[0], psu_pos[1], psu_pos[2], psu[0], psu[1], psu[2]]]);

function collides(a, b) = a[1] < b[1]+b[4] && b[1] < a[1]+a[4] &&
                      a[2] < b[2]+b[5] && b[2] < a[2]+a[5] &&
                      a[3] < b[3]+b[6] && b[3] < a[3]+a[6];
obstacles = concat(
    [["divider wall", div_x, 0, 0, div_th, W, H_base]],
    [for (c = bosses) ["screw boss", c[0]-d_boss/2, c[1]-d_boss/2, 0,
        d_boss, d_boss, H_base]]);

for (i = [0:len(boxes)-1]) {
    a = boxes[i];
    if (a[1] < wall || a[1]+a[4] > L-wall || a[2] < wall ||
        a[2]+a[5] > W-wall || a[3]+a[6] > H_base-3)
        echo(str("WARNING: ", a[0], " touches walls or lid"));
    for (b = obstacles) if (collides(a, b))
        echo(str("WARNING: ", a[0], " collides with ", b[0]));
    for (j = [0:len(boxes)-1]) if (j > i && collides(a, boxes[j]))
        echo(str("WARNING: ", a[0], " collides with ", boxes[j][0]));
}

// ---------- Modules ----------
module terminal_standoff(m) {
    translate([m[0], m[1], 0]) difference() {
        cylinder(d = 9, h = h_standoff);
        translate([0, 0, 1]) cylinder(d = 2.6, h = h_standoff);
    }
}

// embossed text, readable with the MeanWell side at the top
module label(rows, x, y, t, angle = -90) {
    n = len(rows);
    translate([x, y, floor_th-e]) rotate(angle)
        for (i = [0:n-1]) translate([0, ((n-1)/2 - i)*1.5*t, 0])
            linear_extrude(h_text+e)
                text(rows[i], size = t, halign = "center", valign = "center");
}

module labels() {
    for (i = [0:len(pcb)-1]) if (pcb[i][0] == "floor") {
        p = pcb[i];
        rows = names[i];
        chars = max([for (r = rows) len(r)]);
        long_side = max(p[3], p[4]);
        short_side = min(p[3], p[4]);
        t = max(3.8, min(5, (long_side-8)/(0.9*chars)));  // minimum readable when printed
        label(rows, p[1], p[2], t, p[3] > p[4] ? 0 : -90);
    }
    for (i = [0:len(terminals)-1])
        label([term_names[i]], x_term_label, terminals[i][1], 5);
}

// 2D skull, about 6.5 x 8 mm, centered
module skull() {
    difference() {
        union() {
            translate([0, 0.8]) circle(d = 6.5);
            translate([-2, -4]) square([4, 3.5]);
        }
        for (x = [-1.4, 1.4]) translate([x, 0.5]) circle(d = 1.9);
        translate([0, -0.6]) polygon([[-0.6, -0.8], [0.6, -0.8], [0, 0.4]]);
        for (x = [-0.7, 0.7]) translate([x-0.25, -4.1]) square([0.5, 1.7]);
    }
}

// high-voltage warning, between the two 230 V cable holes
module warning_220() {
    translate([202, 50, floor_th-e]) rotate(-90) linear_extrude(h_text+e) {
        translate([-6, 0]) skull();
        translate([3.5, 0]) text("220V", size = 3.8,
            font = "Liberation Sans:style=Bold", halign = "center", valign = "center");
    }
}

// raised outline with its corners on the standoff centers
module outlines() {
    for (p = pcb) if (p[0] == "floor")
        translate([p[1], p[2], floor_th-e]) linear_extrude(h_outline+e)
            difference() {
                square([p[3]+w_outline, p[4]+w_outline], center = true);
                square([p[3]-w_outline, p[4]-w_outline], center = true);
            }
}

// text at the center of the space under the MeanWell
module psu_label() {
    label(["Power supply 220V->5V"],
            psu_pos[0] + psu[0]/2, psu_pos[1] + psu[1]/2, 4.5);
}

module divider() {
    difference() {
        translate([div_x, wall-e, floor_th-e])
            cube([div_th, W-2*wall+2*e, H_base-floor_th+e]);
        for (f = passthroughs) translate([div_x-1, f[0], f[1]]) rotate([0, 90, 0])
            cylinder(d = d_passthrough, h = div_th+2);
    }
}
module rounded_rect(x, y, r) {
    translate([r, r]) offset(r = r) square([x - 2*r, y - 2*r]);
}

module standoffs(p) {
    h = p[5];
    tall = h > 15;                       // tall standoffs (ESP32)
    for (dx = [-1, 1], dy = [-1, 1]) {
        thin = tall && dy == esp_thin_side;
        d = tall ? d_esp_left : d_standoff;
        taper = (d - d_esp_tip)/2;      // 45-degree transition, printable
        translate([p[1] + dx*p[3]/2, p[2] + dy*p[4]/2, 0])
            difference() {
                union() {
                    if (thin) {
                        cylinder(d = d, h = h-h_esp_tip-taper+e);
                        translate([0, 0, h-h_esp_tip-taper])
                            cylinder(d1 = d, d2 = d_esp_tip, h = taper+e);
                        translate([0, 0, h-h_esp_tip])
                            cylinder(d = d_esp_tip, h = h_esp_tip);
                    } else
                        cylinder(d = d, h = h);
                    if (tall) cylinder(d1 = 11, d2 = d, h = 8);  // reinforcement
                }
                // screw hole: at most 12 mm deep from the top
                translate([0, 0, max(1, h-12)]) cylinder(d = d_pcb_hole, h = 13);
            }
    }
}

// through holes with outer countersink
module meanwell_holes() {
    x_out = psu_side == "left" ? 0 : L;
    direction = psu_side == "left" ? 1 : -1;   // inward direction
    depth = (mw_countersink - mw_d)/2;
    for (dy = [-1, 1])
        translate([x_out, W/2 + dy*mw_spacing/2, mw_z]) rotate([0, direction*90, 0]) {
            translate([0, 0, -1]) cylinder(d = mw_d, h = wall+2);
            if (depth > 0) {
                cylinder(d1 = mw_countersink, d2 = mw_d, h = depth);
                translate([0, 0, -1]) cylinder(d = mw_countersink, h = 1+e);
            }
        }
}

module base() {
    difference() {
        linear_extrude(H_base) rounded_rect(L, W, radius);
        meanwell_holes();
        for (f = cable_holes) translate([f[0], f[1], -1])
            cylinder(d = d_cable_hole, h = floor_th+2);
        translate([wall, wall, floor_th])
            linear_extrude(H_base) rounded_rect(L-2*wall, W-2*wall, radius-wall/2);
    }
    difference() {
        for (c = bosses) translate([c[0], c[1], floor_th-e])
            cylinder(d = d_boss, h = H_base-floor_th+e);
        for (c = bosses) translate([c[0], c[1], H_base-boss_hole_depth])
            cylinder(d = d_boss_hole, h = boss_hole_depth+e);
    }
    for (p = pcb) if (p[0] == "floor")
        translate([0, 0, floor_th-e]) standoffs(p);
    for (m = terminals) translate([0, 0, floor_th-e]) terminal_standoff(m);
    divider();
    labels();
    psu_label();
    outlines();
    warning_220();
}

// Lid in assembled position: inner face at z = 0
module lid() {
    clearance = 0.3;
    difference() {
        union() {
            linear_extrude(lid_th) rounded_rect(L, W, radius);
            // alignment lip, interrupted around the bosses
            difference() {
                translate([wall+clearance, wall+clearance, -3])
                    cube([L-2*(wall+clearance), W-2*(wall+clearance), 3+e]);
                translate([wall+clearance+1.5, wall+clearance+1.5, -4])
                    cube([L-2*(wall+clearance+1.5), W-2*(wall+clearance+1.5), 5]);
                for (c = bosses) translate([c[0], c[1], -4])
                    cylinder(d = d_boss+2*clearance, h = 5);
                translate([div_x-clearance, 0, -4]) cube([div_th+2*clearance, W, 5]);
            }
        }
        for (c = bosses) translate([c[0], c[1], 0]) {
            translate([0, 0, -4]) cylinder(d = d_clearance, h = lid_th+5);
            translate([0, 0, lid_th-(d_head-d_clearance)/2])
                cylinder(d1 = d_clearance, d2 = d_head+2*e, h = (d_head-d_clearance)/2+e);
        }
    }
    for (p = pcb) if (p[0] == "lid")
        translate([0, 0, e]) mirror([0, 0, 1]) standoffs(p);
}

module block_label(rows, x, y, z, dx, dy) {
    n = len(rows);
    chars = max([for (r = rows) len(r)]);
    turn = dy > dx;                 // text along the longer side
    long_side = max(dx, dy);
    short_side = min(dx, dy);
    t = min(5, long_side/(0.85*chars), short_side/(1.6*n));
    color("black") translate([x+dx/2, y+dy/2, z+0.2]) rotate(turn ? 90 : 0)
        for (i = [0:n-1]) translate([0, ((n-1)/2 - i)*1.5*t, 0])
            linear_extrude(0.6)
                text(rows[i], size = t, halign = "center", valign = "center");
}

module layout_blocks() {
    colors = concat(["salmon", "deepskyblue", "orange", "violet"],
                    [for (m = terminals) "limegreen"], ["red"]);
    block_names = concat(names, [for (n = term_names) [n]],
                       [["MeanWell"]]);
    for (i = [0:len(boxes)-1]) {
        a = boxes[i];
        color(colors[i]) translate([a[1], a[2], a[3]]) cube([a[4], a[5], a[6]]);
        block_label(block_names[i], a[1], a[2], a[3]+a[6], a[4], a[5]);
    }
}

// ---------- View ----------
if (view == "layout") {
    layout_blocks();
    color("gray") divider();
    for (p = pcb) if (p[0] == "floor")
        translate([0, 0, floor_th-e]) standoffs(p);
    for (m = terminals) translate([0, 0, floor_th-e]) terminal_standoff(m);
    %base();
}
if (view == "print") {
    base();
    // lid flipped, outer face on the print bed
    translate([0, 2*W + 10, lid_th]) rotate([180, 0, 0]) lid();
}
if (view == "assembled") {
    base();
    %translate([0, 0, H_base]) lid();
    if (show_pcb) layout_blocks();
}
if (view == "base") base();
if (view == "lid")
    translate([0, W, lid_th]) rotate([180, 0, 0]) lid();