#!/usr/bin/env bash
#
# Generate 3MF files for all the parts.
# Usage: ./build.sh            (writes into ./3mf/)
#        OUT=somewhere ./build.sh
#
set -euo pipefail

SCAD="$(cd "$(dirname "$0")" && pwd)/drawer.scad"
OUT="${OUT:-$(dirname "$SCAD")/3mf}"
OPENSCAD="${OPENSCAD:-openscad}"

mkdir -p "$OUT"

# build_one <output-name> <-D flags...>
build_one() {
    local name="$1"; shift
    echo "==> $name.3mf"
    "$OPENSCAD" -o "$OUT/$name.3mf" "$@" "$SCAD"
}

build_one drawer_single_botflange -D 'part="drawer"' -D double_height=false -D flange_bottom=true
build_one drawer_double_botflange -D 'part="drawer"' -D double_height=true  -D flange_bottom=true

build_one divider_cross_single -D 'part="cross_single"'
build_one divider_cross_double -D 'part="cross_double"'
build_one divider_cross_half   -D 'part="cross_half"'
build_one divider_long_single  -D 'part="long_single"'
build_one divider_long_double  -D 'part="long_double"'
build_one divider_long_half    -D 'part="long_half"'

build_one fittest_guide -D 'part="fittest_guide"'
build_one fittest_blade -D 'part="fittest_blade"'

build_one label_1col      -D 'part="label1"'
build_one label_2col      -D 'part="label2"'
build_one label_3col      -D 'part="label3"'
build_one label_4col      -D 'part="label4"'
build_one label_5col      -D 'part="label5"'
build_one label_6col      -D 'part="label6"'
build_one label_fullwidth -D 'part="label_full"'

echo
echo "Done. Wrote to: $OUT"
ls -1 "$OUT"
