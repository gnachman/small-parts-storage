# Small Parts Storage Drawers

Parametric OpenSCAD drawers with interlocking dividers for organizing small
parts. Designed for PETG on a Bambu H2D (325 x 320 mm bed) and dimensioned in
inches (the model scales to millimeters on export).

## Features

- Single-height (1.5") and double-height (3.125") drawers, 8.125" wide, 11.25"
  deep.
- Full-width L-shaped handle that grows from the drawer bottom, so it prints
  without support. The flat of its front face is sized for a 9 mm label.
- Side flanges that can be placed at the top or the bottom. Bottom flanges sit
  flat on the plate, so the whole drawer prints support-free; in that mode the
  handle widens to sit flush with the flange edges.
- Divider guides on all four walls: 7 along each side and 7 across each end, so a
  full set of dividers makes an 8 x 8 = 64 compartment grid.
- Dividers with half-lap slots so the lengthwise and crosswise plates interlock
  into an egg-crate grid. Available full-height (single and double) and
  half-height (for single drawers).
- Back-wall label backers that tape to the inside back wall to hold labels for
  the back-row compartments (where the guide ribs block labeling the dividers).
  Grooves clear the ribs; widths span 1 column up to the full drawer width.
- Fit-test coupons for dialing in the divider slot clearance on your printer.

## Requirements

- [OpenSCAD](https://openscad.org/) on your PATH (uses 3MF export).

## Building

Render a single part from the OpenSCAD GUI by setting `part` at the top of
`drawer.scad` (it is a Customizer dropdown), or generate everything at once:

```sh
./build.sh                          # writes 3MF files into ./3mf/
OUT=~/Desktop/parts ./build.sh      # choose the output directory
OPENSCAD=/path/to/openscad ./build.sh
```

Or export one part directly:

```sh
openscad -o drawer.3mf -D 'part="drawer"' -D flange_bottom=true drawer.scad
```

## Parts

Set `part` to one of:

| Value | Description |
|-------|-------------|
| `drawer` | The drawer. `double_height` toggles 1.5" vs 3.125"; `flange_bottom` toggles top vs bottom flanges. |
| `cross_single` / `cross_double` / `cross_half` | Cross dividers (span the width, ride the side-wall guides). |
| `long_single` / `long_double` / `long_half` | Long dividers (span the length, ride the end-wall guides). |
| `label1` ... `label6` | Back-wall label backers spanning 1 to 6 compartment columns (between two dividers). |
| `label_full` | Back-wall label backer spanning the full inside width. |
| `fittest_guide` / `fittest_blade` | Fit-test coupons (see below). |

`build.sh` emits the two bottom-flange drawers, all six divider types, and both
coupons.

## Print orientation

- Drawers are modeled in print orientation (open top up, handle foot and flanges
  on the plate). With bottom flanges they need no support.
- Dividers and the fit-test blade are modeled standing up. Lay them on a face to
  print (the slicer's auto-orient handles this).
- The fit-test guide prints as-is so its slots form the way they do in the
  drawer wall.

## Tuning the divider fit

The divider slides into a slot formed by a pair of ribs. `div_fit` sets the slot
clearance over the plate thickness. FDM gaps print undersize, so this needs
tuning to your printer and filament:

1. Print `fittest_guide` (a strip of slots at several clearances, each engraved
   with its value in thousandths of an inch) and `fittest_blade`.
2. Slide the blade into each slot and pick the one that fits the way you want.
3. Set `div_fit` to that value and re-run `./build.sh`.

## Key parameters (top of `drawer.scad`)

- `double_height`, `flange_bottom` -- drawer variants.
- `div_fit` -- divider slot clearance (tune with the coupons).
- `div_end_gap`, `div_top_gap` -- divider length and height clearance.
- `num_guides_side`, `num_guides_end` -- guide counts (grid density).
- Full dimensions (width, height, depth, wall, handle, flange, guide geometry)
  are all named constants at the top of the file.
