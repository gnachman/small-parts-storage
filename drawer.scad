// =============================================================================
// 3D-printable parts drawer  (PETG, Bambu H2D)
//
// Designed in INCHES. A final scale(inch) converts the model to millimeters so
// the exported STL is the correct physical size in any slicer.
//
// Print orientation: upright, open top facing up, drawer bottom on the plate.
// The L-handle "emanates from the bottom" so its foot sits directly on the
// build plate and needs no support.
// =============================================================================

inch = 25.4;                 // scale factor: 1 inch -> 25.4 mm
$fn = 64;

// ---- What to render -----------------------------------------------------------
// Pick the part here (dropdown in the OpenSCAD Customizer):
part = "drawer"; // [drawer, cross_single, cross_double, cross_half, long_single, long_double, long_half, fittest_guide, fittest_blade, label1, label2, label3, label4, label5, label6, label_full]
double_height = false;       // false = 1.5" tall, true = 3.125" tall

// ---- Overall drawer -----------------------------------------------------------
W       = 8.125;             // outside width (NOT including flanges)
L       = 11.25;             // length (depth into cabinet), excludes handle
H       = double_height ? 3.125 : 1.5;   // outside height
wall    = 0.125;             // side/end wall thickness
floor_t = 0.125;             // bottom thickness

L_inner = L - 2*wall;        // inner clear length
W_inner = W - 2*wall;        // inner clear width

// ---- Flanges (run along each side wall) ---------------------------------------
// flange_bottom = false: flanges at the TOP (needs support under the overhang).
// flange_bottom = true:  flanges at the BOTTOM, flush on the plate (no support).
flange_bottom     = false;   // put the flanges on the bottom instead of the top
flange_proj       = 0.375;   // horizontal projection outward from wall
flange_t          = 0.25;    // nominal (front) thickness
flange_t_back     = 0.125;   // thickness at the very back
flange_taper_len  = 1.0;     // length over which it tapers, at the back

// ---- Handle (L-shaped, full width, on the front) ------------------------------
handle_proj  = 0.813;        // how far it projects out from the front face
handle_vert  = 0.3375;       // straight vertical section, measured on the inside
                             // flat front face = handle_r_in + handle_vert = 0.4"
                             // (10.16mm) to fit a 9mm label with margin
handle_t     = 0.25;         // material thickness of the handle
handle_r_out = 0.25;         // outside radius of the side-profile bend
handle_r_in  = 0.0625;       // small inner radius of the bend

// ---- Divider guides (ribs) ----------------------------------------------------
// Guides on the side walls hold cross dividers (span the width); guides on the
// front/back walls hold long dividers (span the length). Together they let you
// build a grid.
div_thick        = 0.063;    // divider plate thickness
div_fit          = 0.008;    // slot clearance over plate thickness (total, both
                             // sides). Coupon slot "4" (0.004") printed tight in
                             // the real parts, so opened up another 0.004".
slot_gap         = div_thick + div_fit;   // gap between the two ribs of a guide
rib_proj         = 0.188;    // how far each rib projects from the wall
rib_width        = 0.10;     // rib footprint along the wall
rib_fillet       = 0.05;     // fillet radius where rib meets wall
num_guides_side  = 7;        // guides on each side wall (along the length)
num_guides_end   = 7;        // guides on each end wall (across the width)
                             // 7 + 7 dividers => 8 x 8 = 64 compartments

// ---- Divider fit --------------------------------------------------------------
div_slot_fit   = 0.01;       // added to the half-lap slot width for an easy cross
div_lap_over   = 0.02;       // slot cut this far past halfway ("a hair over half")

// ---- Divider plate (printed separately) --------------------------------------
// div_end_gap: total end clearance along the span (each plate edge sits
//   div_end_gap/2 back from the wall). It also has to clear the rib root fillets;
//   at 0.13 the edge sits 0.065" in, well past the ~0.03" the fillets need, and
//   still leaves ~0.123" of rib engagement.
// div_top_gap: how far the plate top stays below the rim.
div_end_gap = 0.13;          // total span clearance (was 0.08; +0.05 to shorten)
div_top_gap = 0.08;          // clearance below the rim (plate height)

// ---- Back-wall label backers --------------------------------------------------
// A plate that sticks (double-sided tape) to the inside of the back wall to
// carry labels for the back-row compartments, where the end-wall guide ribs
// block labeling the dividers themselves. Grooves on the wall-facing side clear
// the ribs so the plate sits flat. Widths span a whole number of compartment
// columns: the smallest (1 column) fits between two dividers in adjacent guides;
// label_full spans the entire inside width.
label_front      = 0.06;     // solid plate in front of the deepest groove
label_cut_clear  = 0.02;     // clearance around each rib inside its groove
label_edge_clear = 0.02;     // gap to the bounding divider rib (or side wall)
label_h_clear    = 0.02;     // gap below the rim

// =============================================================================
// Assembly dispatch
// =============================================================================
// Divider interior heights (plate sits on the floor, floor at z = floor_t)
single_in = 1.5   - floor_t;             // single-height drawer interior
double_in = 3.125 - floor_t;             // double-height drawer interior
dh_single = single_in - div_top_gap;     // full plate, single drawer
dh_double = double_in - div_top_gap;     // full plate, double drawer
dh_half   = single_in / 2;               // half-height plate, single drawer

scale(inch) {
    if      (part == "drawer")       drawer();
    // cross dividers span the WIDTH, ride in the side-wall guides, slot from TOP
    else if (part == "cross_single") divider(W_inner, num_guides_end, dh_single, true);
    else if (part == "cross_double") divider(W_inner, num_guides_end, dh_double, true);
    else if (part == "cross_half")   divider(W_inner, num_guides_end, dh_half,   true);
    // long dividers span the LENGTH, ride in the end-wall guides, slot from BOTTOM
    else if (part == "long_single")  divider(L_inner, num_guides_side, dh_single, false);
    else if (part == "long_double")  divider(L_inner, num_guides_side, dh_double, false);
    else if (part == "long_half")    divider(L_inner, num_guides_side, dh_half,   false);
    // fit-test coupons: print both, slide the blade into the guide to feel the fit
    else if (part == "fittest_guide") fittest_guide();
    else if (part == "fittest_blade") fittest_blade();
    // back-wall label backers: labelN spans N compartment columns between two
    // dividers; label_full spans the whole inside width.
    else if (part == "label1") label_backer(1);
    else if (part == "label2") label_backer(2);
    else if (part == "label3") label_backer(3);
    else if (part == "label4") label_backer(4);
    else if (part == "label5") label_backer(5);
    else if (part == "label6") label_backer(6);
    else if (part == "label_full") label_backer(num_guides_end + 1, true, true);
}

// =============================================================================
// Drawer
// =============================================================================
module drawer() {
    union() {
        shell();
        handle();
        flange(right = true);
        flange(right = false);
        ribs();
    }
}

// ---- Hollow box, open top -----------------------------------------------------
module shell() {
    difference() {
        cube([W, L, H]);
        // interior cavity, extends above H to leave the top open
        translate([wall, wall, floor_t])
            cube([W_inner, L_inner, H]);   // height > (H - floor_t) => open top
    }
}

// ---- L-handle -----------------------------------------------------------------
// Side profile drawn in (u = Y depth, v = Z height), then extruded across the
// full width X. Foot bottom sits on the plate (z = 0); front face is at
// y = -handle_proj. The outer (bottom-front) corner is rounded by handle_r_out;
// the inner elbow gets a small handle_r_in fillet. The straight vertical section
// above that fillet is handle_vert tall (measured on the inside).
module handle() {
    front_y  = -handle_proj;                 // outer front face
    foot_top = handle_t;                     // top of the horizontal leg
    back_y   = front_y + handle_t;           // inner/back face of vertical leg
    top_z    = foot_top + handle_r_in + handle_vert;   // top of handle
    foot_back = wall;                        // overlap into the front wall/floor

    // With bottom flanges, widen the handle so its sides are flush with the
    // outer edges of the flanges; otherwise keep it flush with the drawer sides.
    hx0 = flange_bottom ? -flange_proj : 0;
    hw  = flange_bottom ? W + 2*flange_proj : W;

    translate([hx0, 0, 0]) rotate([90, 0, 90]) linear_extrude(height = hw)
        handle_section(front_y, foot_top, back_y, top_z, foot_back);
}

module handle_section(front_y, foot_top, back_y, top_z, foot_back) {
    ri = handle_r_in;
    ro = handle_r_out;
    union() {
        difference() {
            union() {
                // horizontal foot (bottom leg)
                translate([front_y, 0]) square([foot_back - front_y, foot_top]);
                // vertical leg
                translate([front_y, 0]) square([handle_t, top_z]);
            }
            // round the outer bottom-front corner
            difference() {
                translate([front_y, 0]) square([ro, ro]);
                translate([front_y + ro, ro]) circle(r = ro);
            }
        }
        // fillet the inner elbow (adds material in the crook)
        difference() {
            translate([back_y, foot_top]) square([ri, ri]);
            translate([back_y + ri, foot_top + ri]) circle(r = ri);
        }
    }
}

// ---- Side flange --------------------------------------------------------------
// Profile in (u = Y, v = Z): top flush at z = H, thickness = flange_t, tapering
// to flange_t_back over the last flange_taper_len at the back (to ease loading).
module flange(right = true) {
    if (right)
        translate([W - wall, 0, 0])
            rotate([90, 0, 90]) linear_extrude(flange_proj + wall) flange_section();
    else
        translate([wall, 0, 0]) mirror([1, 0, 0])
            rotate([90, 0, 90]) linear_extrude(flange_proj + wall) flange_section();
}

module flange_section() {
    if (flange_bottom)
        // bottom flush on the plate; top face tapers down at the back
        polygon([
            [0,                     0],
            [L,                     0],
            [L,                     flange_t_back],
            [L - flange_taper_len,  flange_t],
            [0,                     flange_t]
        ]);
    else
        // top flush with the rim; underside tapers up at the back
        polygon([
            [0,                     H - flange_t],
            [L - flange_taper_len,  H - flange_t],
            [L,                     H - flange_t_back],
            [L,                     H],
            [0,                     H]
        ]);
}

// ---- Divider guides -----------------------------------------------------------
// Guide pairs on all four walls, each running the full inner height. Side walls
// get num_guides_side pairs along the length; end walls get num_guides_end pairs
// across the width. All four sets come from one local pattern (wall at x = 0,
// ribs projecting +X, guides distributed along +Y) placed with transforms.
module ribs() {
    translate([0, 0, floor_t]) linear_extrude(H - floor_t) {
        // left wall
        translate([wall, wall])            guide_ribs(L_inner, num_guides_side);
        // right wall
        translate([W - wall, wall]) mirror([1, 0])
                                           guide_ribs(L_inner, num_guides_side);
        // front wall
        translate([W - wall, wall]) rotate(90)
                                           guide_ribs(W_inner, num_guides_end);
        // back wall
        translate([wall, L - wall]) rotate(-90)
                                           guide_ribs(W_inner, num_guides_end);
    }
}

// n guide pairs, equally spaced along local +Y over `span`.
module guide_ribs(span, n) {
    for (k = [1 : n]) {
        yc = k * span / (n + 1);
        rib_local(yc - slot_gap/2 - rib_width);   // one rib of the pair
        rib_local(yc + slot_gap/2);               // the other
    }
}

// One rib in the local frame: projects +X from the wall at x = 0, footprint
// y0..y0+rib_width. The close operation (dilate then erode) fillets the concave
// root corners and rounds the rib tip. Applied per-rib so it never bridges the
// divider slot.
module rib_local(y0) {
    offset(r = -rib_fillet) offset(r = +rib_fillet)
    union() {
        translate([0, y0]) square([rib_proj, rib_width]);
        // thin strip buried in the wall, wider than the rib, to form the corners
        translate([-rib_fillet, y0 - rib_fillet])
            square([rib_fillet, rib_width + 2*rib_fillet]);
    }
}

// =============================================================================
// Divider plate with half-lap slots so cross and long dividers interlock into
// an egg-crate grid. Shown standing in drawer orientation (length along X,
// thickness along Y, height along Z); to print, lay it on a face (rotate 90
// about X) so the notches print support-free.
//
//   span      : inner span the plate bridges (W_inner or L_inner)
//   n_cross   : number of perpendicular dividers it crosses (= slots)
//   dh        : plate height
//   from_top  : true  -> slots open at the top    (cross dividers)
//               false -> slots open at the bottom (long dividers)
//
// Cross dividers slot from the top, long dividers from the bottom, so at every
// crossing a top slot mates with a bottom slot. Each slot is cut a hair past
// half depth (div_lap_over) so the two plates seat flush without binding.
// =============================================================================
module divider(span, n_cross, dh, from_top) {
    len    = span - div_end_gap;             // fits between the two guide slots
    slot_w = div_thick + div_slot_fit;
    depth  = dh/2 + div_lap_over;            // just over halfway

    difference() {
        cube([len, div_thick, dh]);
        for (i = [1 : n_cross]) {
            // slot centre in plate coords: crossing sits at i*span/(n_cross+1)
            // from the wall; plate starts div_end_gap/2 in from the wall.
            xc = i * span / (n_cross + 1) - div_end_gap/2;
            z0 = from_top ? dh - depth : -1;
            translate([xc - slot_w/2, -1, z0])
                cube([slot_w, div_thick + 2, depth + 1]);
        }
    }
}

// =============================================================================
// Fit-test coupons: a strip of wall carrying several guides, each at a DIFFERENT
// slot clearance, printed in the SAME orientation as the drawer wall (ribs
// vertical) so the slots print the way they will in the drawer, plus one blade
// the width of a real divider edge. Print both, slide the blade into each slot,
// find the one that feels right, and set div_fit to that value. The clearance
// of each slot (in thousandths of an inch) is engraved on top next to it.
//
// fittest_fits: the div_fit values to test, in inches, one slot each.
// Default brackets the current estimate: 0.004 and 0.001 are the two you asked
// for (0.003" and 0.006" tighter than the 0.007" coupon you printed), with
// 0.003 and 0.002 in between.
// =============================================================================
fittest_fits  = [0.004, 0.003, 0.002, 0.001];  // clearances to test (inches)
fittest_h     = 1.0;         // coupon height (short, just enough to feel the fit)
fittest_pitch = 0.4;         // spacing between test slots along the strip
fittest_base  = 0.19;        // wall-slab thickness behind the ribs (for stability)
fittest_lbl   = 0.12;        // engraved digit size
fittest_lbl_d = 0.02;        // engraved digit depth

module fittest_guide() {
    n   = len(fittest_fits);
    len = n * fittest_pitch;
    difference() {
        linear_extrude(fittest_h)
        union() {
            translate([-fittest_base, 0]) square([fittest_base, len]);  // wall
            for (i = [0 : n-1]) {
                g  = div_thick + fittest_fits[i];        // this slot's rib gap
                yc = (i + 0.5) * fittest_pitch;
                rib_local(yc - g/2 - rib_width);
                rib_local(yc + g/2);
            }
        }
        // engrave the clearance (thou) on top, on the wall behind each slot
        for (i = [0 : n-1]) {
            yc = (i + 0.5) * fittest_pitch;
            translate([-fittest_base/2, yc, fittest_h - fittest_lbl_d])
                linear_extrude(fittest_lbl_d + 0.01)
                    text(str(round(fittest_fits[i] * 1000)),
                         size = fittest_lbl, halign = "center", valign = "center");
        }
    }
}

module fittest_blade() {
    // reaches from the wall out past the rib tips, div_end_gap/2 back like a real
    // divider, so it also exercises the fillet clearance at the root.
    translate([div_end_gap/2, 0, 0])
        cube([rib_proj + 0.25, div_thick, fittest_h]);
}

// =============================================================================
// Back-wall label backer.
//   cols       : number of compartment columns spanned
//   left_open  : true if the left end butts a side wall (no rib to clear),
//                false if it butts a divider (clear that guide's near rib)
//   right_open : same for the right end
// Modeled flat for printing: width along X, full interior height along Y,
// thickness along Z, with the smooth label face on the bed (z = 0) and the
// rib-clearing grooves opening upward, so it prints support-free. The interior
// guide lines it spans (always ribs, whether or not a divider is inserted) each
// get a full-height groove on the back (wall) face.
// =============================================================================
module label_backer(cols, left_open = false, right_open = false) {
    p        = W_inner / (num_guides_end + 1);       // guide pitch
    half_env = slot_gap/2 + rib_width + rib_fillet;  // guide centre to rib edge
    gdepth   = rib_proj + label_cut_clear;           // groove depth
    gwidth   = 2*half_env + 2*label_cut_clear;       // groove width (clears a pair)
    thick    = gdepth + label_front;
    h        = single_in - label_h_clear;

    left_in  = left_open  ? label_edge_clear : half_env + label_edge_clear;
    right_in = right_open ? label_edge_clear : half_env + label_edge_clear;
    width    = cols*p - left_in - right_in;

    difference() {
        cube([width, h, thick]);
        // groove per interior guide line (back face is the top, z = thick)
        for (j = [1 : cols-1]) {
            gx = j*p - left_in;                      // guide x in plate coords
            translate([gx - gwidth/2, -1, thick - gdepth])
                cube([gwidth, h + 2, gdepth + 1]);
        }
    }
}
